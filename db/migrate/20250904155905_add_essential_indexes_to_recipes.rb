class AddEssentialIndexesToRecipes < ActiveRecord::Migration[7.2]
  def change
    # 1. Composite index for the most common filter combination
    add_index :recipes, [ :cook_time_mins, :rating ]

    # 2. Individual index for rating (since it's used alone in sorting/filtering)
    add_index :recipes, :rating

    # 3. Individual index for cook_time (since it's used alone in filtering)
    add_index :recipes, :cook_time_mins
  end
end
