# frozen_string_literal: true

module ExceptionHandler
  class QuickBooksError < StandardError; end
  class ServiceError < StandardError; end
  class CheckoutError < StandardError; end
  class WebhookError < StandardError; end
  class CsvGeneratorError < StandardError; end
end
