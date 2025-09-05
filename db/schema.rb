# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[7.2].define(version: 2025_09_04_155905) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "plpgsql"

  create_table "recipes", force: :cascade do |t|
    t.string "title"
    t.integer "cook_time_mins"
    t.integer "prep_time_mins"
    t.float "rating"
    t.jsonb "ingredients"
    t.string "image_url"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.tsvector "ingredients_tsvector"
    t.index ["cook_time_mins", "rating"], name: "index_recipes_on_cook_time_mins_and_rating"
    t.index ["cook_time_mins"], name: "index_recipes_on_cook_time_mins"
    t.index ["ingredients_tsvector"], name: "index_recipes_on_ingredients_tsvector", using: :gin
    t.index ["rating"], name: "index_recipes_on_rating"
  end
end
