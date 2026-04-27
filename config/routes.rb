require "sidekiq/web"

Rails.application.routes.draw do
  devise_for :users

  authenticate :user do
    mount Sidekiq::Web => "/sidekiq"
  end

  resources :prompts do
    resources :comments, only: [:create]
    resources :test_runs, only: [:create], controller: :prompt_test_runs
  end

  root "prompts#index"
end
