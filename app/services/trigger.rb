# frozen_string_literal: true

class Trigger
  def self.call
    yield
  end
end
