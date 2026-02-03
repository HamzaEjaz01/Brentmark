# frozen_string_literal: true

class ApplicationService
  include ExceptionHandler

  def self.call(*args, &block)
    new(*args, &block).call(&block)
  end
end
