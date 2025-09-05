class AddFullTextSearchToRecipes < ActiveRecord::Migration[7.2]
  def up
    add_column :recipes, :ingredients_tsvector, :tsvector
    add_index :recipes, :ingredients_tsvector, using: :gin

    execute <<~SQL
      CREATE OR REPLACE FUNCTION recipes_generate_tsvector()
      RETURNS trigger AS $$
      BEGIN
        NEW.ingredients_tsvector := to_tsvector('english',#{' '}
          array_to_string(ARRAY(
            SELECT jsonb_array_elements_text(NEW.ingredients)
          ), ' ')
        );
        RETURN NEW;
      END;
      $$ LANGUAGE plpgsql;
    SQL

    execute <<~SQL
      CREATE TRIGGER recipes_tsvector_update
      BEFORE INSERT OR UPDATE OF ingredients ON recipes
      FOR EACH ROW EXECUTE FUNCTION recipes_generate_tsvector();
    SQL
  end

  def down
    execute "DROP TRIGGER IF EXISTS recipes_tsvector_update ON recipes"
    execute "DROP FUNCTION IF EXISTS recipes_generate_tsvector()"
    remove_index :recipes, :ingredients_tsvector
    remove_column :recipes, :ingredients_tsvector
  end
end
