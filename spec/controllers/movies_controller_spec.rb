require 'rails_helper'

RSpec.describe MoviesController, type: :controller do
  describe 'GET search_tmdb' do
    before do
      @movies = [double('movie1'), double('movie2')]

      @terms = {
        title: 'Batman',
        release_year: '2005',
        language: 'en'
      }
    end

    it 'calls the movie search method' do
      expect(Movie).to receive(:find_in_tmdb)
        .with(@terms).and_return(@movies)

      get :search_tmdb, params: @terms
    end

    it 'renders the search page' do
      allow(Movie).to receive(:find_in_tmdb).and_return(@movies)

      get :search_tmdb, params: @terms

      expect(response).to render_template(:search_tmdb)
    end

    it 'makes the movies available to the view' do
      allow(Movie).to receive(:find_in_tmdb).and_return(@movies)

      get :search_tmdb, params: @terms

      expect(assigns(:movies)).to eq(@movies)
    end
  end

  describe 'POST add_movie' do
    before do
      @movie = {
        title: 'Batman Begins',
        rating: 'R',
        description: 'A movie about Batman',
        release_date: '2005-06-15'
      }
    end

    it 'adds a movie to the database' do
      expect {
        post :add_movie, params: { movie: @movie }
      }.to change(Movie, :count).by(1)
    end

    it 'redirects to the search page' do
      post :add_movie, params: { movie: @movie }

      expect(response).to redirect_to(search_path)
    end
  end
end