Rails.application.routes.draw do
  resource :registration, only: %i[ new create ]
  resource :session
  resources :passwords, param: :token

  # Google OAuth (omniauth middleware handles the request phase at /auth/:provider)
  get "auth/:provider/callback", to: "omniauth_callbacks#create"
  get "auth/failure", to: "omniauth_callbacks#failure"

  # App sections. Home (`/`) is the hub; the agent is a section at /agent.
  # English route/controller names; user-facing labels come from t().
  get "agent", to: "agent#show", as: :agent
  resources :messages, only: :create
  resource :goal, only: :update
  get "diary", to: "diary#show", as: :diary
  get "diary/calendar", to: "diary#calendar", as: :diary_calendar
  resources :meal_entries, only: %i[ create show update destroy ]
  resources :foods
  # Reading a label off its photos happens before the food exists, so there is no
  # id to hang it from: the form posts the just-picked photos, gets its fields
  # back filled in, and nothing is persisted along the way.
  resource :food_extraction, only: :create
  resource :dietary_profile, only: %i[ edit update ]
  resource :training_profile, only: %i[ edit update ]
  # Blocks are saved one by one from the training screen; the owning profile comes
  # from Current.user, so they need no parent id in the path.
  resources :training_blocks, only: %i[ new create edit update destroy ]
  get "theory", to: "theory#index", as: :theory
  get "theory/:approach", to: "theory#show", as: :theory_approach
  resource :profile, only: %i[ show update ]
  resource :settings, only: %i[ show update ]
  resource :password_change, only: %i[ edit update ]
  resource :account, only: :destroy

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  root "home#show"
end
