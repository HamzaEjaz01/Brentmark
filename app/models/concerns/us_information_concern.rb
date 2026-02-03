# frozen_string_literal: true

module UsInformationConcern
  extend ActiveSupport::Concern

  included do
    def self.fetch_us_information(key, state_name = nil)
      us_states = read_city_states_file['states']

      case key
      when 'city'
        us_states[state_name].presence || us_states.values.flatten
      when 'state_name'
        us_states.keys
      end
    end

    def self.fetch_us_zip_codes
      read_city_states_file['zip_codes'].map(&:to_s)
    end

    def self.read_city_states_file
      YAML.load_file('config/locales/state_cities.yml')['us_info']
    end
  end
end
