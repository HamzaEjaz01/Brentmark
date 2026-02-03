# frozen_string_literal: true

class Numeric
  def percent_of(num)
    ((num / 100) * to_f)
  end
end
