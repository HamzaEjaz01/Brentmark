# frozen_string_literal: true

Dir[Rails.root.join('lib', 'brentmark', '**', '*.rb')].each { |f| require f }
Dir[Rails.root.join('lib', 'social_share', '**', '*.rb')].each { |f| require f }
