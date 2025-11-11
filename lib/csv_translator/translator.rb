# frozen_string_literal: true

require_relative "language_code"
require_relative "csv_file_finder"
require_relative "deepl_translator"
require_relative "csv_processor"

module CsvTranslator
  class Translator
    def initialize(api_key:, base_dir: "csvs_to_translate", target_language:, translator: DeeplTranslator)
      @base_dir = base_dir
      @target_language = LanguageCode.normalize(target_language)
      @translator = translator.new(api_key: api_key)
      @file_finder = CsvFileFinder.new(base_dir)
    end

    def translate_all
      csv_files = @file_finder.find_all

      if csv_files.empty?
        puts "No CSV files found in #{@base_dir}"
        return
      end

      csv_files.each do |csv_path|
        process_file(csv_path)
      end
    end

    private

    def process_file(csv_path)
      puts "Processing: #{csv_path} (target language: #{@target_language})"

      processor = CsvProcessor.new(csv_path, @translator, @target_language)
      result = processor.process

      if result
        if result[:translated] > 0
          puts "  ✓ Translated #{result[:translated]} rows, skipped #{result[:skipped]} rows"
        else
          puts "  No translations needed (skipped #{result[:skipped]} rows)"
        end
      end
    end
  end
end
