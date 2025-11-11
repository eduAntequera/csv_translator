# frozen_string_literal: true

module CsvTranslator
  class CsvFileFinder
    def initialize(directory)
      @directory = directory
    end

    def find_all
      Dir.glob(File.join(@directory, "**", "*.csv"))
    end
  end
end

