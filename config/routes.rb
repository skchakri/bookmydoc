Rails.application.routes.draw do
  # Root
  root 'pages#home'

  # Authentication
  get 'login', to: 'sessions#new'
  post 'login', to: 'sessions#create'
  delete 'logout', to: 'sessions#destroy'

  get 'signup', to: 'registrations#new'
  post 'signup', to: 'registrations#create'
  get 'verify_otp', to: 'registrations#verify_otp'
  post 'verify_otp', to: 'registrations#confirm_otp'

  # Patient namespace
  namespace :patients do
    resource :dashboard, only: [:show]
    resource :profile, only: [:edit, :update] do
      post :add_allergy
      delete 'remove_allergy/:id', action: :remove_allergy, as: :remove_allergy
      post :add_surgery
      delete 'remove_surgery/:id', action: :remove_surgery, as: :remove_surgery
    end
    resource :medical_history, only: [:index] do
      collection do
        post :create_condition
        post :create_medication
        post :create_prescription
        post :create_report
      end
      member do
        patch 'update_condition/:id', action: :update_condition, as: :update_condition
        delete 'destroy_condition/:id', action: :destroy_condition, as: :destroy_condition
        patch 'update_medication/:id', action: :update_medication, as: :update_medication
        delete 'destroy_medication/:id', action: :destroy_medication, as: :destroy_medication
        delete 'destroy_prescription/:id', action: :destroy_prescription, as: :destroy_prescription
        delete 'destroy_report/:id', action: :destroy_report, as: :destroy_report
      end
    end
  end

  # Doctor namespace
  namespace :doctors do
    resource :dashboard, only: [:show]
    resource :profile, only: [:edit, :update]
    resources :appointment_slots
    resources :blocked_slots, only: [:create, :destroy]
    resource :qr_code, only: [:show] do
      get :download
      get :generate_image
    end
  end

  # Labs namespace
  namespace :labs do
    resources :report_uploads, only: [:index, :new, :create] do
      member do
        post :analyze
      end
    end
  end

  # Admin namespace
  namespace :admin do
    resource :dashboard, only: [:show]
    resources :users do
      member do
        post :verify
      end
    end
    resources :symptom_reports, only: [:index, :show]
    resources :appointments, only: [:index, :show]
    resources :audit_logs, only: [:index]
  end

  # Public resources
  resources :doctors, only: [:index, :show], param: :slug do
    resources :reviews, only: [:create]
  end
  resources :symptom_reports, only: [:new, :create, :show]

  # Appointments
  resources :appointments do
    collection do
      post :reorder
    end
    member do
      get :payment_confirm
      post :payment_confirm
      get :queue_status
    end
  end

  # Test orders and results
  resources :test_orders, only: [:index, :show, :create]
  resources :test_result_uploads, only: [:new, :create, :show] do
    member do
      post :review
    end
  end

  # Authorized downloads for sensitive medical files (ownership enforced per
  # request instead of the bare, shareable Active Storage blob route).
  get 'downloads/report/:id', to: 'medical_downloads#report', as: :download_report
  get 'downloads/prescription/:id', to: 'medical_downloads#prescription', as: :download_prescription
  get 'downloads/test_result/:id', to: 'medical_downloads#test_result', as: :download_test_result
  get 'downloads/appointment_screenshot/:id', to: 'medical_downloads#appointment_screenshot', as: :download_appointment_screenshot

  # Notifications
  resources :notifications, only: [:index] do
    member do
      post :mark_read
    end
    collection do
      post :mark_all_read
    end
  end

  # Messages
  resources :messages, only: [:index, :create] do
    member do
      post :mark_as_read
    end
  end

  # API routes
  namespace :api do
    get 'autocomplete/doctors', to: 'autocomplete#doctors'
    get 'autocomplete/specializations', to: 'autocomplete#specializations'
  end

  # Health check
  get 'up', to: 'rails/health#show', as: :rails_health_check
end
