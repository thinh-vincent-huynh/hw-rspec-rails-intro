Rails.application.routes.draw do
  resources :movies
  root :to => redirect('/movies')
  get '/search', to: 'movies#search_tmdb', as: :search
  post '/add_movie', to: 'movies#add_movie', as: :add_movie
end
