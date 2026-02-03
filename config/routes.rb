# frozen_string_literal: true

require 'sidekiq/web'
require 'sidekiq/cron/web'

Rails.application.routes.draw do
  namespace :api do
    namespace :v1 do
      namespace :curator do
        get 'verify_member', to: 'memberships#verify_user', as: :verify_user
        get 'verify_member_curator', to: 'memberships#verify_user_curator', as: :verify_user_curator

        resources :notifications, only: %i[index show] do
          collection do
            get :mark_notified
            get :bulk_read
            get :recent_notifications_count
          end
        end
      end
    end
  end

  authenticated :user do
    mount Sidekiq::Web => '/sidekiq', constraints: AdministratorConstraint.new
  end

  root 'products#index'
  devise_for :users, controllers: { registrations: 'registrations', sessions: 'sessions', passwords: 'passwords', confirmations: 'confirmations' }

  devise_scope :user do
    get 'my-account', to: 'devise/sessions#new'
    get 'users/sign_out', to: 'sessions#curator_sign_out'
  end

  concern :product_manageable do
    collection do
      post :destroy_all
      get :export_csv
      patch :sort
    end

    member do
      patch :deactivate
      patch :activate
    end
  end

  concern :categorizable do
    member do
      get :confirm_before_destroy
      patch :deactivate
      patch :activate
    end
  end

  namespace :bpanel do
    root 'users#index'

    resources :products, concerns: :product_manageable
    resources :media, concerns: :product_manageable

    resources :categories, except: [:destroy], concerns: :categorizable
    resources :media_categories, except: [:destroy], concerns: :categorizable

    resources :users do
      collection do
        post :destroy_multiple
        get :export_csv
      end

      member do
        post :impersonate
        get :new_note
        post :create_note
        post :send_invitation
        put  :notification_emails
        patch :confirm_email
        get :licensee_popup
      end
    end
    resources :coupon_codes
    resources :user_product_versions, only: %i[index update destroy] do
      collection do
        get 'user_subscriptions/:user_id', to: 'user_product_versions#user_subscriptions', as: :user_subscriptions
        get :export_csv
        post :bulk_update
        post :bulk_renew
        get :send_bulk_invitation
        get :bulk_invitations_popup
        post :bulk_manual_renew
      end

      member do
        get :renew_subscription
        get :new_note
        post :create_note
        get :subscription_with_same_expiry
        post :manual_renew_subscription
      end
    end
    resources :product_versions, only: %i[index show]
    resources :notes, only: [:show, :edit, :update, :destroy]
    resources :notifications do
      member do
        patch :activate
        get :copy
      end
    end
    resources :alerts do
      patch :activate, on: :member
    end

    resource :tiny_mce, only: [] do
      post :upload, on: :collection
    end
    resources :signatures

    get '/quickbooks/connect', to: 'quickbooks#connect'
    get '/quickbooks/callback', to: 'quickbooks#callback'
  end

  resources :products, only: %i[index show]
  resources :media, only: %i[index]

  resources :user_cards, only: %i[create destroy update]
  resource :profile, only: %i[show update] do
    get 'toggle_marketting_emails_subscription/:user_id', to: 'profiles#toggle_marketting_emails_subscription', as: :toggle_marketting_emails_subscription
    get :reset_password
    put :update_password
    get :unsubscribe
    put :update_email_subscription
  end

  resource :cart do
    post :add_to_cart
    get :remove_from_cart
    get :show_cart
    patch :update_line_item_quantity
    patch :add_membership_to_cart
    patch :reset
  end

  resources :checkout do
    collection do
      get :customer_information
      patch :coupon_verification
      patch :billing_information
      patch :confirmation
    end
  end

  resources :order_histories, only: %i[show edit update] do
    member do
      delete :soft_delete
    end
  end
  resource :portal_policy, only: %i[show] do
    collection do
      get :download_pdf
    end

    put 'accept_portal_policy/:id', to: 'portal_policies#accept_portal_policy', as: :accept_portal_policy
  end
  resource :dashboard, only: %i[show] do
    member do
      get 'download_update/:id', to: 'dashboards#download_update', as: :download_update
      get 'product_updates/:id', to: 'dashboards#product_updates', as: :product_updates
      get 'online_invoice_popup/:id', to: 'dashboards#online_invoice_popup', as: :online_invoice_popup
    end
    get 'toggle_autorenew/:purchased_product_id', to: 'dashboards#toggle_autorenew', as: :toggle_autorenew
    put 'manual_renew_subscription/:purchased_product_id', to: 'dashboards#manual_renew_subscription', as: :manual_renew_subscription
    get 'launch_app/:purchased_product_id', to: 'dashboards#launch_app', as: :launch_app
    get 'browser_instructions', to: 'dashboards#browser_instructions', as: :browser_instructions
    get :auto_renew_popup
    get :manual_renew_popup
    post :set_auto_renew
    post :bulk_manual_renew
    get 'download_publication/:purchased_product_id', to: 'dashboards#download_publication', as: :download_publication
    get :acknowledge_alerts
    get 'membership_content/:purchased_product_id', to: 'dashboards#membership_content', as: :membership_content
    get 'auto_renew_instructions', to: 'dashboards#auto_renew_instructions', as: :auto_renew_instructions
    get 'invoice_instructions', to: 'dashboards#invoice_instructions', as: :invoice_insrtuctions
    get 'manual_renew_instructions', to: 'dashboards#manual_renew_instructions', as: :manual_renew_instructions
  end

  resources :notifications, only: %i[index show] do
    collection do
      get :mark_notified
      get :bulk_read
    end
  end


  resources :quickbooks_webhooks, only: [] do
    collection do
      post :webhook
    end
  end

  resource :product_license, only: %i[show new create destroy]
end
