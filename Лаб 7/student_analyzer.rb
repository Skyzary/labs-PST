# frozen_string_literal: true

require 'csv'

module StudentResults
  class ValidationError < StandardError; end
  class StorageError < StandardError; end

  Record = Struct.new(:name, :subject, :grade, keyword_init: true)

  class Analyzer
    GRADE_RANGE = (0..100).freeze

    attr_reader :records, :warnings

    def initialize(records = [], warnings = [])
      @records = records
      @warnings = warnings
    end

    def self.from_csv(file_path)
      warnings = []

      unless File.exist?(file_path)
        warnings << "Файл '#{file_path}' не знайдено. Роботу розпочато з порожнього списку."
        return new([], warnings)
      end

      if File.zero?(file_path)
        warnings << "Файл '#{file_path}' порожній. Роботу розпочато з порожнього списку."
        return new([], warnings)
      end

      records = []
      begin
        rows = CSV.read(file_path, headers: true, encoding: 'UTF-8')
        validate_headers!(rows.headers)

        rows.each_with_index do |row, index|
          line_number = index + 2
          begin
            records << parse_row(row)
          rescue ValidationError => e
            warnings << "Рядок #{line_number} пропущено: #{e.message}"
          end
        end
      rescue CSV::MalformedCSVError => e
        raise StorageError, "Некоректний формат CSV у файлі '#{file_path}': #{e.message}"
      rescue Errno::EACCES, Errno::ENOENT => e
        raise StorageError, "Не вдалося прочитати файл '#{file_path}': #{e.message}"
      end

      new(records, warnings)
    end

    def self.validate_headers!(headers)
      required = %w[name subject grade]
      normalized = Array(headers).compact.map { |h| h.to_s.strip.downcase }
      missing = required - normalized
      return if missing.empty?

      raise StorageError, "Відсутні обов'язкові колонки CSV: #{missing.join(', ')}"
    end

    def self.parse_row(row)
      hash = row.to_h.transform_keys { |k| k.to_s.strip.downcase }
      build_record(name: hash['name'], subject: hash['subject'], grade: hash['grade'])
    end

    def self.build_record(name:, subject:, grade:)
      clean_name = name.to_s.strip
      clean_subject = subject.to_s.strip
      raise ValidationError, "ім'я студента не може бути порожнім" if clean_name.empty?
      raise ValidationError, 'назва предмета не може бути порожньою' if clean_subject.empty?

      parsed_grade = parse_grade(grade)
      Record.new(name: clean_name, subject: clean_subject, grade: parsed_grade)
    end

    def self.parse_grade(raw_grade)
      str = raw_grade.to_s.strip
      raise ValidationError, "некоректна оцінка '#{raw_grade}'" unless /\A-?\d+\z/.match?(str)

      value = Integer(str, 10)
      unless GRADE_RANGE.cover?(value)
        raise ValidationError, "оцінка #{value} має бути в межах від #{GRADE_RANGE.begin} до #{GRADE_RANGE.end}"
      end

      value
    end

    def save_csv(file_path)
      CSV.open(file_path, 'w', write_headers: true, headers: %w[name subject grade], encoding: 'UTF-8') do |csv|
        @records.each do |record|
          csv << [record.name, record.subject, record.grade]
        end
      end
    rescue SystemCallError => e
      raise StorageError, "Помилка збереження у файл '#{file_path}': #{e.message}"
    end

    def student_averages
      @records
        .group_by(&:name)
        .transform_values do |student_records|
          sum = student_records.sum(&:grade)
          (sum.to_f / student_records.size).round(2)
        end
    end

    def sorted_students_by_average
      student_averages.sort_by { |name, avg| [-avg, name] }
    end

    def best_students
      averages = student_averages
      return [] if averages.empty?

      max_avg = averages.values.max
      averages.select { |_, avg| avg == max_avg }.to_a
    end

    def worst_students
      averages = student_averages
      return [] if averages.empty?

      min_avg = averages.values.min
      averages.select { |_, avg| avg == min_avg }.to_a
    end

    def subject_statistics
      @records
        .group_by(&:subject)
        .transform_values do |subject_records|
          grades = subject_records.map(&:grade)
          {
            count: grades.size,
            average: (grades.sum.to_f / grades.size).round(2),
            max: grades.max,
            min: grades.min
          }
        end
        .sort_by { |subject, _| subject }
        .to_h
    end

    def find_student(query)
      clean_query = query.to_s.strip.downcase
      raise ValidationError, "пошуковий запит не може бути порожнім" if clean_query.empty?

      @records.select { |r| r.name.downcase.include?(clean_query) }
    end

    def add_grade(name:, subject:, grade:)
      record = self.class.build_record(name: name, subject: subject, grade: grade)
      existing = find_exact(record.name, record.subject)
      raise ValidationError, "Оцінка для '#{record.name}' з предмета '#{record.subject}' вже існує" if existing

      @records << record
      record
    end

    def update_grade(name:, subject:, grade:)
      record = find_exact(name, subject)
      raise ValidationError, "Запис для '#{name}' з предмета '#{subject}' не знайдено" unless record

      record.grade = self.class.parse_grade(grade)
      record
    end

    def delete_grade(name:, subject:)
      record = find_exact(name, subject)
      raise ValidationError, "Запис для '#{name}' з предмета '#{subject}' не знайдено" unless record

      @records.delete(record)
      record
    end

    private

    def find_exact(name, subject)
      n = name.to_s.strip.downcase
      s = subject.to_s.strip.downcase
      @records.find { |r| r.name.downcase == n && r.subject.downcase == s }
    end
  end
end
