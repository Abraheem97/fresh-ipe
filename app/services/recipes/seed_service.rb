# app/services/recipes/seeder.rb
module Recipes
  class SeedService
    def seed
      return 0 if Recipe.exists?

      json_file_path = Rails.root.join("db", "recipes-en.json")
      recipes_data = JSON.parse(File.read(json_file_path))

      Recipe.transaction do
        recipes_data.each do |recipe_data|
          recipe = Recipe.create!(
            title: recipe_data["title"],
            cook_time_mins: recipe_data["cook_time"],
            prep_time_mins: recipe_data["prep_time"],
            ingredients: recipe_data["ingredients"],
            rating: recipe_data["ratings"],
            image_url: recipe_data["image"]
          )

          recipe.update_column(:ingredients, recipe.ingredients)
        end
      end

      recipes_data.count
    rescue => e
      Rails.logger.error "Failed to seed recipes: #{e.message}"
      0
    end
  end
end
