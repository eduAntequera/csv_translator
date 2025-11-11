# frozen_string_literal: true

module CsvTranslator
  class MockTranslator
    def initialize(api_key:)
      @api_key = api_key
    end

    def translate(text, source_language: "EN", target_language:)
      "#{text} (mocked, mock api key: #{@api_key})"
    end
  end
end