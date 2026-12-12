class MoviesController < ApplicationController
  before_action :set_movie, only: %i[ show edit update destroy ]

  # GET /movies or /movies.json
  def index
    @all_ratings = Movie.all_ratings
  
    raw_ratings = params[:ratings]
  
    raw_ratings = raw_ratings.keys if raw_ratings.is_a?(ActionController::Parameters) ||
                                      raw_ratings.is_a?(Hash)
  
    if raw_ratings.present?
      @ratings_to_show = Array(raw_ratings).reject(&:blank?)
      session[:ratings] = @ratings_to_show
    else
      @ratings_to_show = session[:ratings] || @all_ratings
    end
  
    sort_param = params[:sort_by].presence_in(%w[title release_date])
  
    if sort_param
      @sort_by = sort_param
      session[:sort_by] = @sort_by
    else
      @sort_by = session[:sort_by] || "title"
    end
  
    @movies = Movie.with_ratings(@ratings_to_show, @sort_by)
  end
  

  # GET /movies/1 or /movies/1.json
  def show
  end

  # GET /movies/new
  def new
    @movie = Movie.new
  end

  # GET /movies/1/edit
  def edit
  end

  # POST /movies or /movies.json
  def create
    @movie = Movie.new(movie_params)

    respond_to do |format|
      if @movie.save
        format.html { redirect_to @movie, notice: "Movie was successfully created." }
        format.json { render :show, status: :created, location: @movie }
      else
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: @movie.errors, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /movies/1 or /movies/1.json
  def update
    respond_to do |format|
      if @movie.update(movie_params)
        format.html { redirect_to @movie, notice: "Movie was successfully updated." }
        format.json { render :show, status: :ok, location: @movie }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @movie.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /movies/1 or /movies/1.json
  def destroy
    @movie.destroy!

    respond_to do |format|
      format.html { redirect_to movies_path, status: :see_other, notice: "Movie was successfully destroyed." }
      format.json { head :no_content }
    end
  end

  def search_tmdb
    @movies = []

    return if params.slice(:title, :release_year, :language, :commit).empty?

    if params[:title].blank?
      flash.now[:alert] = "Please fill in all required fields!"
      return
    end

    search_terms = {
      title: params[:title].strip,
      release_year: params[:release_year],
      language: params[:language]
    }

    @movies = Movie.find_in_tmdb(search_terms)

    if @movies.empty?
      flash.now[:alert] = "No movies found with given parameters!"
    end

    rescue Faraday::Error, JSON::ParserError
    flash.now[:alert] = "Unable to search TMDb. Please try again."
  end

  def add_movie
    movie = Movie.new(movie_params)

    if movie.title.present? && movie.save
      flash[:success] =
        "#{movie.title} was successfully added to RottenPotatoes."
    else
      flash[:alert] = "Could not add movie."
    end

    redirect_to search_path
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_movie
      @movie = Movie.find(params[:id])
    end

    # Only allow a list of trusted parameters through.
    def movie_params
      params.require(:movie).permit(:title, :rating, :description, :release_date)
    end
end