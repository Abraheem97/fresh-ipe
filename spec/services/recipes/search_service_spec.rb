# spec/services/recipes/search_service_spec.rb
require 'rails_helper'

RSpec.describe Recipes::SearchService do
  let(:ingredients) { [ 'flour', 'sugar', 'eggs' ] }
  let(:base_params) { { ingredient_search_terms: ingredients } }

  let!(:recipe1) do
    Recipe.create!(
      title: 'Chocolate Cake',
      ingredients: [ '2 cups flour', '1 cup sugar', '3 eggs', 'cocoa powder' ],
      cook_time_mins: 45,
      prep_time_mins: 15,
      rating: 4.8,
      image_url: 'cake.jpg'
    )
  end

  let!(:recipe2) do
    Recipe.create!(
      title: 'Sugar Cookies',
      ingredients: [ '3 cups flour', '2 cups sugar', '2 eggs', 'vanilla' ],
      cook_time_mins: 12,
      prep_time_mins: 20,
      rating: 4.5,
      image_url: 'cookies.jpg'
    )
  end

  let!(:recipe3) do
    Recipe.create!(
      title: 'Bread',
      ingredients: [ '4 cups flour', 'yeast', 'water', 'salt' ],
      cook_time_mins: 180,
      prep_time_mins: 10,
      rating: 4.2,
      image_url: 'bread.jpg'
    )
  end

  before do
    # Update tsvector for all recipes for querying
    Recipe.find_each do |r|
      r.update_column(:ingredients_tsvector, 
        Recipe.connection.execute(
          "SELECT to_tsvector('english', array_to_string(ARRAY(SELECT jsonb_array_elements_text('#{r.ingredients.to_json}'::jsonb)), ' '))"
        ).first['to_tsvector']
      )
    end
  end

  describe '#initialize' do
    it 'sets default parameters' do
      service = described_class.new(ingredient_search_terms: ingredients)
      expect(service.page_number).to eq(1)
      expect(service.page_size).to eq(10)
      expect(service.sort_by).to eq(:relevance)
    end

    it 'strips and removes empty search terms' do
      service = described_class.new(ingredient_search_terms: [ ' flour ', ' sugar', '', '  ' ])
      expect(service.ingredient_search_terms).to eq([ 'flour', 'sugar' ])
    end
  end

  describe '#search' do
    context 'with empty search terms' do
      it 'returns empty result' do
        service = described_class.new(ingredient_search_terms: [])
        result = service.search
        expect(result[:total_count]).to eq(0)
        expect(result[:results]).to be_empty
      end
    end

    context 'with basic ingredient search' do
      it 'finds recipes containing ingredients' do
        service = described_class.new(**base_params)
        result = service.search
        expect(result[:total_count]).to eq(3)
      end

      it 'calculates missing ingredients count' do
        service = described_class.new(**base_params)
        result = service.search
        recipes_with_missing = result[:results].select { |r| r[:missing_ingredients_count] > 0 }
        expect(recipes_with_missing.size).to be > 0
      end
    end

    context 'with must_contain_all flag' do
      it 'finds recipes containing all ingredients when true' do
        service = described_class.new(**base_params.merge(must_contain_all: true))
        result = service.search

        expect(result[:total_count]).to eq(2)
      end

      it 'finds recipes containing any ingredients when false' do
        service = described_class.new(**base_params.merge(must_contain_all: false))
        result = service.search
        expect(result[:total_count]).to eq(3)
      end
    end

    context 'with cook_time_filter' do
      it 'filters by under_30_min range' do
        service = described_class.new(**base_params.merge(cook_time_filter: 'under_30_min'))
        result = service.search
        result[:results].each do |item|
          expect(item.cook_time_mins).to be <= 30
        end
      end
    end

    context 'with rating_filter' do
      it 'filters by 5_star rating' do
        service = described_class.new(**base_params.merge(rating_filter: '5_star'))
        result = service.search
        result[:results].each do |item|
          expect(item.rating).to be >= 4.75
        end
      end
    end

    context 'with sorting' do
      it 'sorts by relevance by default' do
        service = described_class.new(**base_params)
        result = service.search

        missing_counts = result[:results].map { |r| r[:missing_ingredients_count] }
        expect(missing_counts).to eq(missing_counts.sort)
      end

      it 'sorts by rating' do
        service = described_class.new(**base_params.merge(sort_by: :rating))
        result = service.search
        ratings = result[:results].map { |r| r.rating }
        expect(ratings).to eq(ratings.sort.reverse)
      end
    end
  end
end
