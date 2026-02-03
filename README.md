# Brentmark Protal
Customer portal for selling and managing subscriptions/memberships/licenses with an admin back-office, integrating QuickBooks (OAuth + webhooks), OneLogin SSO, Vimeo media uploads, and scheduled Sidekiq automation.

### Setup Dependecies

* ruby 2.6.5
* rails 6.0.1
* mysql

### Run Setup

* bundle install
* rails db:create
* rails db:schema:load
* rails webpacker:install

### Setup Tools

* webpacker
* rubocop
