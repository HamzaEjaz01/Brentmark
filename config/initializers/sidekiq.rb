# frozen_string_literal: true

require 'sidekiq'

Encoding.default_external = Encoding::UTF_8
schedule_file = Rails.root.join('config', 'schedule.yml')

if File.exist?(schedule_file) && (Rails.env.staging? || Rails.env.production?)
  Sidekiq::Cron::Job.load_from_hash YAML.safe_load(ERB.new(File.read(schedule_file)).result)
end
