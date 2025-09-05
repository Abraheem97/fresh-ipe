# app/controllers/recipes_controller.rb
class RecipesController < ApplicationController
  def index
    @ingredients = params[:ingredients].to_s.split(",").map(&:strip).reject(&:empty?)

    if @ingredients.empty?
      @show_results = false
      return
    end

    @show_results = true
    @page = params[:page].to_i || 1

    searcher = Recipes::SearchService.new(
      ingredient_search_terms: @ingredients,
      cook_time_filter: params[:cook_time],
      rating_filter: params[:rating],
      page_number: @page,
      must_contain_all: params[:must_contain_all] == "true",
      sort_by: params[:sort_by],
      page_size: 12
    )

    @search_results = searcher.search
  end
end
