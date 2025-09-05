module RecipesHelper
  def cook_time_options
    [
      [ "Any cook time", "" ],
      [ "Under 5 minutes", "under_5_min" ],
      [ "Under 15 minutes", "under_15_min" ],
      [ "Under 30 minutes", "under_30_min" ],
      [ "Under 60 minutes", "under_60_min" ],
      [ "1-2 hours", "1_to_2_hours" ],
      [ "2-3 hours", "2_to_3_hours" ],
      [ "4+ hours", "over_4_hours" ]
    ]
  end

  def rating_options
    [
      [ "Any rating", "" ],
      [ "5 star rating", "5_star" ],
      [ "4+ star rating", "4_star" ],
      [ "3+ star rating", "3_star" ]
    ]
  end

  def sort_options
    [
      [ "Best Match", "relevance" ],
      [ "Highest Rated", "rating" ],
      [ "Quickest Prep", "prep_time" ],
      [ "Quickest Cook", "cook_time" ]
    ]
  end

  def normalize_ingredients(list)
    Array(list).map { |i| i.to_s.downcase.strip }.reject(&:blank?)
  end

  def ingredient_match?(ingredient, selected_ingredients)
    ing = ingredient.to_s.downcase
    normalize_ingredients(selected_ingredients).any? { |s| ing.include?(s) }
  end

  def ingredient_color_class(ingredient, selected_ingredients)
    ingredient_match?(ingredient, selected_ingredients) ? "text-success" : "text-danger"
  end

  def normalized_image_url(url)
    return if url.blank?

    if url.include?("imagesvc.meredithcorp.io")
      # extract the real image URL from the query string
      CGI.parse(URI.parse(url).query)["url"].first
    else
      url
    end
  rescue
    nil
  end
end
