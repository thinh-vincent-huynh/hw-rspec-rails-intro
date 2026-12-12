class Movie < ApplicationRecord
  def self.all_ratings
    %w[G PG PG-13 R]
  end

  def self.with_ratings(ratings, sort_by)
    if ratings.nil?
      all.order sort_by
    else
      where(rating: ratings.map(&:upcase)).order sort_by
    end
  end

  def self.find_in_tmdb(search_terms, api_key = ENV['TMDB_API_KEY'])
    url = 'https://api.themoviedb.org/3/search/movie'

    query = {
      api_key: api_key,
      query: search_terms[:title]
    }

    if search_terms[:release_year].present?
      query[:year] = search_terms[:release_year]
    end

    if search_terms[:language] == 'en'
      query[:language] = 'en-US'
    end

    response = Faraday.get(url, query)

    unless response.success?
      raise Faraday::Error, "TMDb returned #{response.status}"
    end

    data = JSON.parse(response.body)
    movies = []

    data['results'].each do |result|
      if search_terms[:language] == 'en' &&
        result['original_language'] != 'en'
        next
      end

      movie = Movie.new(
        title: result['title'],
        description: result['overview'],
        release_date: result['release_date'].presence,
        rating: 'R'
      )

      movies << movie
    end

    movies
  end
end
