# frozen_string_literal: true

require "csv"

module CsvTranslator
  class CsvProcessor
    REFERENCE_VALUE_COLUMNS = ["reference value", "reference_value"].freeze
    VALUE_COLUMN = "value".freeze

    def initialize(file_path, translator, target_language)
      @file_path = file_path
      @translator = translator
      @target_language = target_language
    end

    def process
      rows, headers, column_keys = read_csv
      return unless column_keys

      translated_count, skipped_count = translate_rows(rows, headers, column_keys)

      write_csv(rows, headers) if translated_count > 0

      { translated: translated_count, skipped: skipped_count }
    end

    private

    def read_csv
      rows = []
      headers = nil
      reference_value_key = nil
      value_key = nil

      CSV.foreach(@file_path, headers: true) do |row|
        if headers.nil?
          headers = row.headers
          column_keys = find_column_keys(headers)
          return [nil, nil, nil] unless column_keys

          reference_value_key = column_keys[:reference_value]
          value_key = column_keys[:value]
        end

        rows << row.to_h
      end

      [rows, headers, { reference_value: reference_value_key, value: value_key }]
    end

    def find_column_keys(headers)
      reference_value_key = headers.find do |h|
        REFERENCE_VALUE_COLUMNS.include?(h&.downcase&.strip)
      end

      value_key = headers.find { |h| h&.downcase&.strip == VALUE_COLUMN }

      unless reference_value_key && value_key
        puts "  Warning: Required columns not found. Skipping #{@file_path}"
        puts "  Available columns: #{headers.inspect}"
        return nil
      end

      { reference_value: reference_value_key, value: value_key }
    end

    def translate_rows(rows, headers, column_keys)
      translated_count = 0
      skipped_count = 0

      rows.each do |row_hash|
        reference_value = row_hash[column_keys[:reference_value]]
        current_value = row_hash[column_keys[:value]]

        if should_skip?(reference_value, current_value)
          skipped_count += 1
          next
        end

        puts "  Waiting 1 seconds before next translation..."
        sleep(1)

        if translate_row(row_hash, reference_value, column_keys[:value])
          translated_count += 1
        else
          skipped_count += 1
        end
      end

      [translated_count, skipped_count]
    end

    def should_skip?(reference_value, current_value)
      # Skip if reference_value is empty or nil
      return true if reference_value.nil? || reference_value.to_s.strip.empty?

      # Skip if value already exists
      return true if current_value && !current_value.to_s.strip.empty?

      false
    end

    def translate_row(row_hash, reference_value, value_key)
      text_to_translate = reference_value.to_s.strip

      begin
        translated_text = @translator.translate(
          text_to_translate,
          source_language: "EN",
          target_language: @target_language
        )
        row_hash[value_key] = translated_text
        puts "  Translated: '#{text_to_translate}' -> '#{translated_text}'"
        true
      rescue => e
        puts "  Error translating '#{text_to_translate}': #{e.message}"
        false
      end
    end

    def write_csv(rows, headers)
      CSV.open(@file_path, "w", write_headers: true, headers: headers) do |csv|
        rows.each do |row_hash|
          csv << headers.map { |header| row_hash[header] }
        end
      end
    end
  end
end

