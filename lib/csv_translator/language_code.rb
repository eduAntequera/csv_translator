# frozen_string_literal: true

module CsvTranslator
  class LanguageCode
    LANGUAGE_MAP = {
      "es" => "ES",  # Spanish
      "fr" => "FR",  # French
      "de" => "DE",  # German
      "it" => "IT",  # Italian
      "pt" => "PT",  # Portuguese
      "pl" => "PL",  # Polish
      "ru" => "RU",  # Russian
      "ja" => "JA",  # Japanese
      "zh" => "ZH",  # Chinese
    }.freeze

    def self.normalize(lang_code)
      new(lang_code).normalize
    end

    def initialize(lang_code)
      @lang_code = lang_code
    end

    def normalize
      # Convert lowercase codes to uppercase (e.g., "es" -> "ES")
      normalized = @lang_code.to_s.upcase

      # Check if it's a valid language code
      valid_codes = LANGUAGE_MAP.values
      unless valid_codes.include?(normalized)
        # Try to find it in the map
        found = LANGUAGE_MAP[@lang_code.to_s.downcase]
        return found if found
      end

      normalized
    end

    def self.supported_codes
      LANGUAGE_MAP.values.sort
    end
  end
end

