# frozen_string_literal: true

require_relative 'student_analyzer'

module StudentResults
  class CLI
    DEFAULT_DATA_FILE = File.expand_path('students.csv', __dir__)

    def initialize(file_path: DEFAULT_DATA_FILE)
      @file_path = file_path
      @analyzer = Analyzer.from_csv(@file_path)
      @dirty = false
    end

    def run
      print_startup_warnings

      loop do
        print_menu
        print 'Оберіть дію: '
        choice = $stdin.gets&.strip
        break if choice.nil?

        case choice
        when '1' then show_all_records
        when '2' then show_student_averages
        when '3' then show_best_and_worst
        when '4' then show_subject_stats
        when '5' then show_sorted_students
        when '6' then search_student
        when '7' then add_grade
        when '8' then update_grade
        when '9' then delete_grade
        when '10' then save_changes
        when '0'
          confirm_exit
          break
        else
          puts 'Невідома команда. Оберіть пункт від 0 до 10.'
        end
      end
    end

    private

    def print_startup_warnings
      return if @analyzer.warnings.empty?

      puts "\nПопередження під час завантаження:"
      @analyzer.warnings.each { |w| puts "  - #{w}" }
    end

    def print_menu
      status = @dirty ? ' (є незбережені зміни)' : ''
      puts <<~MENU

        === Аналіз результатів студентів#{status} ===
        1. Показати список студентів з оцінками
        2. Середня оцінка кожного студента
        3. Найкращий і найгірший студент
        4. Статистика за предметами
        5. Сортувати студентів за середньою оцінкою (за спаданням)
        6. Пошук студента за іменем
        7. Додати оцінку
        8. Змінити оцінку
        9. Видалити оцінку
        10. Зберегти зміни у файл
        0. Вийти
      MENU
    end

    def show_all_records
      records = @analyzer.records
      if records.empty?
        puts 'Список оцінок порожній.'
        return
      end

      puts format("\n%-20s %-18s %s", "Ім'я", 'Предмет', 'Оцінка')
      puts '-' * 48
      records.each do |r|
        puts format('%-20s %-18s %d', r.name, r.subject, r.grade)
      end
    end

    def show_student_averages
      averages = @analyzer.student_averages
      if averages.empty?
        puts 'Немає даних для підрахунку.'
        return
      end

      puts "\nСередні оцінки студентів:"
      averages.each { |name, avg| puts "  #{name}: #{format('%.2f', avg)}" }
    end

    def show_best_and_worst
      best = @analyzer.best_students
      worst = @analyzer.worst_students
      if best.empty?
        puts 'Немає даних для визначення.'
        return
      end

      puts "\nНайкращий студент:"
      best.each { |name, avg| puts "  #{name} (#{format('%.2f', avg)})" }
      puts 'Найгірший студент:'
      worst.each { |name, avg| puts "  #{name} (#{format('%.2f', avg)})" }
    end

    def show_subject_stats
      stats = @analyzer.subject_statistics
      if stats.empty?
        puts 'Немає даних за предметами.'
        return
      end

      puts format("\n%-18s %-8s %-10s %-10s %-10s", 'Предмет', 'К-сть', 'Середнє', 'Макс', 'Мін')
      puts '-' * 58
      stats.each do |subject, s|
        puts format('%-18s %-8d %-10.2f %-10d %-10d', subject, s[:count], s[:average], s[:max], s[:min])
      end
    end

    def show_sorted_students
      sorted = @analyzer.sorted_students_by_average
      if sorted.empty?
        puts 'Немає даних для сортування.'
        return
      end

      puts "\nРейтинг студентів за середньою оцінкою:"
      sorted.each_with_index do |(name, avg), idx|
        puts "  #{idx + 1}. #{name} — #{format('%.2f', avg)}"
      end
    end

    def search_student
      print "Введіть ім'я (або частину імені): "
      query = $stdin.gets&.strip
      matches = @analyzer.find_student(query)
      if matches.empty?
        puts "Студента за запитом '#{query}' не знайдено."
        return
      end

      puts "\nЗнайдені записи:"
      matches.each { |r| puts "  #{r.name} | #{r.subject}: #{r.grade}" }
    rescue ValidationError => e
      puts "Помилка: #{e.message}"
    end

    def add_grade
      name, subject, grade = prompt_record_fields
      record = @analyzer.add_grade(name: name, subject: subject, grade: grade)
      @dirty = true
      puts "Додано: #{record.name} — #{record.subject}: #{record.grade}"
    rescue ValidationError => e
      puts "Помилка валідації: #{e.message}"
    end

    def update_grade
      name, subject, grade = prompt_record_fields
      record = @analyzer.update_grade(name: name, subject: subject, grade: grade)
      @dirty = true
      puts "Оновлено: #{record.name} — #{record.subject}: #{record.grade}"
    rescue ValidationError => e
      puts "Помилка: #{e.message}"
    end

    def delete_grade
      print "Ім'я студента: "
      name = $stdin.gets&.strip
      print 'Предмет: '
      subject = $stdin.gets&.strip

      record = @analyzer.delete_grade(name: name, subject: subject)
      @dirty = true
      puts "Видалено: #{record.name} — #{record.subject}"
    rescue ValidationError => e
      puts "Помилка: #{e.message}"
    end

    def save_changes
      @analyzer.save_csv(@file_path)
      @dirty = false
      puts "Зміни збережено у файл '#{@file_path}'."
    rescue StorageError => e
      puts "Помилка збереження: #{e.message}"
    end

    def confirm_exit
      return puts('До побачення!') unless @dirty

      print 'Є незбережені зміни. Зберегти перед виходом? (y/n): '
      answer = $stdin.gets&.strip&.downcase
      save_changes if %w[y yes так т].include?(answer)
      puts 'До побачення!'
    end

    def prompt_record_fields
      print "Ім'я студента: "
      name = $stdin.gets&.strip
      print 'Предмет: '
      subject = $stdin.gets&.strip
      print 'Оцінка (0..100): '
      grade = $stdin.gets&.strip
      [name, subject, grade]
    end
  end
end
