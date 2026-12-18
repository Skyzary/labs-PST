# frozen_string_literal: true

require_relative 'cli'

if __FILE__ == $PROGRAM_NAME
  file_path = ARGV[0] || StudentResults::CLI::DEFAULT_DATA_FILE

  begin
    StudentResults::CLI.new(file_path: file_path).run
  rescue StudentResults::StorageError => e
    warn "Критична помилка: #{e.message}"
    exit 1
  end
end
