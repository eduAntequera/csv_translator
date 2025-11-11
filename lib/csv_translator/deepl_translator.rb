# frozen_string_literal: true

require "deepl"

module CsvTranslator
  class DeeplTranslator
    def initialize(api_key:)
      @api_key = api_key
      configure
    end

    def translate(text, source_language: "EN", target_language:)
      translation = DeepL.translate(text, source_language, target_language, model_type: 'prefer_quality_optimized')
      # Handle both string response and object with .text attribute
      translation.respond_to?(:text) ? translation.text : translation.to_s
    end

    private

    def configure
      DeepL.configure do |config|
        config.auth_key = @api_key
        config.host = 'https://api-free.deepl.com'
      end
    end
  end
end

