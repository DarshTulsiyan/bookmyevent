Rails.application.routes.draw do
  mount ActionCable.server => "/cable"
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  # root "posts#index"
  post "/stripe/webhook", to: "stripe_webhooks#create"
  root "events#index"

  get "/signup", to: "users#new", as: :signup
  post "/signup", to: "users#create"

  resources :admin_access_requests,
            only: %i[new create],
            path: "admin-access-requests",
            as: :access_applications

  get "/login", to: "sessions#new", as: :login
  post "/login", to: "sessions#create"

  delete "/logout", to: "sessions#destroy", as: :logout

  get "/account", to: "home#account", as: :account
  get "/organizer", to: "organizer#dashboard", as: :organizer_dashboard

resources :bookings, only: %i[create show] do
  post :checkout, on: :member
  delete :cancel, on: :member
end
  resources :tickets, only: :create do
    member { delete :cancel }
  end
  resources :waitlist_entries, only: %i[create destroy]
  get "/my-tickets", to: "tickets#index", as: :my_tickets
  get "/my-tickets/:id/qr", to: "tickets#qr", as: :my_ticket_qr

  get "/admin", to: "admin#dashboard", as: :admin
  get "/admin/users", to: "admin#users", as: :admin_users
  get "/admin/events/pending", to: "admin#pending_events", as: :admin_pending_events
  get "/admin/events/published", to: "admin#published_events", as: :admin_published_events
  get "/admin/events/rejected", to: "admin#rejected_events", as: :admin_rejected_events

  namespace :admin do
    resources :access_requests,
              only: %i[index show],
              path: "access-requests" do
      member do
        patch :approve
        patch :reject
      end
    end
  end

  resources :events, only: %i[index show new create edit update] do
    post "tiers", to: "ticket_tiers#create", as: :tiers
    patch "tiers/:tier_id", to: "ticket_tiers#update", as: :tier
    delete "tiers/:tier_id", to: "ticket_tiers#destroy"

    # Organizer attendee check-in (organizer of this event only).
    get "check-in", to: "check_ins#show", as: :check_in
    post "check-in/qr", to: "check_ins#qr", as: :check_in_qr
    get "check-in/status", to: "check_ins#status", as: :check_in_status
    get "check-in/search", to: "check_ins#search", as: :check_in_search
    get "check-in/tickets/:ticket_id", to: "check_ins#ticket", as: :check_in_ticket
    post "check-in/tickets/:ticket_id", to: "check_ins#create"

    member do
      patch :withdraw_for_editing
      patch :approve
      patch :reject
      patch :submit_for_review
      get :authorization_document
    end
  end
end
