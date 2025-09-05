class CreateRecipes < ActiveRecord::Migration[7.2]
  def change
    create_table :recipes do |t|
      t.string :title
      t.integer :cook_time_mins
      t.integer :prep_time_mins
      t.float :rating
      t.jsonb :ingredients
      t.string :image_url

      t.timestamps
    end
  end
end
