require 'rails_helper'

RSpec.describe Movie, type: :model do
  describe '.find_in_tmdb' do
    before do
      @terms = {
        title: 'Batman',
        language: 'en'
      }

      @results = {
        results: [
          {
            title: 'Batman Begins',
            overview: 'A movie about Batman',
            release_date: '2005-06-15',
            original_language: 'en'
          }
        ]
      }

      stub_request(:get, %r{api\.themoviedb\.org/3/search/movie})
        .to_return(status: 200, body: @results.to_json)
    end

    it 'returns matching movies' do
      movies = Movie.find_in_tmdb(@terms)

      expect(movies.first.title).to eq('Batman Begins')
    end

    it 'gives movies an R rating' do
      movies = Movie.find_in_tmdb(@terms)

      expect(movies.first.rating).to eq('R')
    end

    it 'does not save search results' do
      expect {
        Movie.find_in_tmdb(@terms)
      }.not_to change(Movie, :count)
    end

    it 'returns an empty list when nothing matches' do
      stub_request(:get, %r{api\.themoviedb\.org/3/search/movie})
        .to_return(status: 200, body: { results: [] }.to_json)

      expect(Movie.find_in_tmdb(@terms)).to eq([])
    end
  end
end