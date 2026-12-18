# frozen_string_literal: true

module EventSystem
  # Замикання: повертає Lambda з внутрішнім лічильником,
  # яка дозволяє щонайбільше `limit` публікацій за весь час роботи.
  def self.create_rate_limiter(limit)
    raise ArgumentError, 'Ліміт має бути невід’ємним цілим числом' unless limit.is_a?(Integer) && limit >= 0

    count = 0
    ->(_event, _data) do
      return false if count >= limit

      count += 1
      true
    end
  end

  class EventBus
    Subscription = Struct.new(:id, :event, :handler, keyword_init: true)

    attr_reader :error_logs

    def initialize(rate_limiter: nil)
      @subscriptions = []
      @filters = Hash.new { |h, k| h[k] = [] }
      @middlewares = []
      @next_id = 1
      @rate_limiter = rate_limiter
      @history = []
      @error_logs = []
    end

    def subscribe(event, &block)
      raise ArgumentError, 'Потрібен блок обробника події' unless block_given?

      id = @next_id
      @next_id += 1
      @subscriptions << Subscription.new(id: id, event: event.to_sym, handler: block)
      id
    end

    def unsubscribe(id)
      removed = @subscriptions.reject! { |sub| sub.id == id }
      !removed.nil?
    end

    def filter(event, condition)
      raise ArgumentError, 'Умова фільтра має бути Lambda' unless condition.is_a?(Proc) && condition.lambda?

      @filters[event.to_sym] << condition
      self
    end

    def use(&middleware)
      raise ArgumentError, 'Потрібен блок middleware' unless block_given?

      @middlewares << middleware
      self
    end

    def publish(event, data = {})
      event_key = event.to_sym
      payload = data.is_a?(Hash) ? data.dup : data

      if @rate_limiter && !@rate_limiter.call(event_key, payload)
        @history << { event: event_key, status: :rejected, reason: :rate_limit, success: 0, errors: 0 }
        return false
      end

      dispatched = false
      dispatch = lambda do |ev, d|
        dispatched = true
        unless passes_filters?(ev, d)
          @history << { event: ev, status: :rejected, reason: :filter, success: 0, errors: 0 }
          return false
        end

        execute_handlers(ev, d)
      end

      chain = @middlewares.reverse.reduce(dispatch) do |next_step, mw|
        ->(ev, d) { mw.call(ev, d, next_step) }
      end

      result = chain.call(event_key, payload)
      unless dispatched
        @history << { event: event_key, status: :rejected, reason: :middleware, success: 0, errors: 0 }
      end
      result
    end

    def stats
      {
        published_events: @history.count { |entry| entry[:status] == :published },
        rejected_events: @history.count { |entry| entry[:status] == :rejected },
        successful_handlers: @history.sum { |entry| entry[:success] },
        handler_errors: @history.sum { |entry| entry[:errors] }
      }
    end

    private

    def passes_filters?(event_key, data)
      @filters[event_key].all? { |condition| condition.call(data) }
    end

    def execute_handlers(event_key, data)
      matching = @subscriptions.select { |sub| sub.event == event_key }
      success_count = 0
      error_count = 0

      matching.each do |sub|
        sub.handler.call(data)
        success_count += 1
      rescue StandardError => e
        error_count += 1
        @error_logs << "[#{event_key}] Помилка в обробнику ##{sub.id}: #{e.class} — #{e.message}"
      end

      @history << { event: event_key, status: :published, success: success_count, errors: error_count }
      true
    end
  end
end
