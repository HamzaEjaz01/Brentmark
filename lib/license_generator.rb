# frozen_string_literal: true

class LicenseGenerator
  class << self
    def generate_code(number)
      charset = Array('A'..'Z') + Array('a'..'z') + Array('0'..'9')
      Array.new(number) { charset.sample }.join
    end

    def random_number(number = 999_999)
      SecureRandom.random_number(number)
    end
  end
end
