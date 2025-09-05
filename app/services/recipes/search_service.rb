module Recipes
  class SearchService
    attr_reader :ingredient_search_terms, :page_number, :page_size, :cook_time_filter,
                :rating_filter, :must_contain_all, :sort_by

    TIME_RANGES = {
      "under_5_min" => 0..5,
      "under_15_min" => 0..15,
      "under_30_min" => 0..30,
      "under_60_min" => 0..60,
      "1_to_2_hours" => 61..120,
      "2_to_3_hours" => 121..180,
      "over_4_hours" => 241..9999
    }.freeze

    RATING_THRESHOLDS = {
      "5_star" => 5.0,
      "4_star" => 4.0,
      "3_star" => 3.0
    }.freeze

    def initialize(ingredient_search_terms:, page_number: 1, page_size: 10,
                   cook_time_filter: nil, rating_filter: nil,
                   must_contain_all: false, sort_by: :relevance)
      @ingredient_search_terms = Array(ingredient_search_terms).map(&:strip).reject(&:empty?)
      @page_number = page_number
      @page_size = page_size
      @cook_time_filter = cook_time_filter
      @rating_filter = rating_filter
      @must_contain_all = must_contain_all
      @sort_by = sort_by
    end

    def search
      return empty_result if ingredient_search_terms.empty?

      tsq = build_tsquery(must_contain_all ? " AND " : " OR ")
      count_tsq = build_tsquery(" OR ")
      base_query = build_fts_query(tsq, count_tsq)
      base_query = apply_cook_time_filter(base_query) if cook_time_filter.present?
      base_query = apply_rating_filter(base_query) if rating_filter.present?
      base_query = apply_sql_sorting(base_query, tsq)

      paginated = base_query.page(page_number).per(page_size)

      {
        results: paginated,
        total_count: paginated.total_count,
        current_page: paginated.current_page,
        total_pages: paginated.total_pages
      }
    end

    private

    def build_tsquery(op)
      query_str = ingredient_search_terms.join(op)
      ActiveRecord::Base.send(
        :sanitize_sql_array,
        ["websearch_to_tsquery('english', ?)", query_str]
      )
    end

    def build_fts_query(tsq, count_tsq)
      Recipe
        .where("ingredients_tsvector @@ #{tsq}")
        .select(<<~SQL.squish)
          recipes.*,
          COALESCE(jsonb_array_length(recipes.ingredients), 0)
          - (
              SELECT COUNT(*)
              FROM jsonb_array_elements_text(recipes.ingredients) AS el(ingredient)
              WHERE to_tsvector('english', el.ingredient) @@ #{count_tsq}
            ) AS missing_ingredients_count
        SQL
    end

    def apply_cook_time_filter(query)
      range = TIME_RANGES[cook_time_filter]
      return query unless range

      if range.begin.zero?
        query.where("cook_time_mins <= ?", range.end)
      else
        query.where("cook_time_mins BETWEEN ? AND ?", range.begin, range.end)
      end
    end

    def apply_rating_filter(query)
      threshold = RATING_THRESHOLDS[rating_filter]
      return query unless threshold

      query.where("rating >= ?", threshold)
    end

    def apply_sql_sorting(query, tsq)
      case sort_by.to_sym
      when :relevance
      query.order(Arel.sql("missing_ingredients_count ASC, ts_rank(ingredients_tsvector, #{tsq}) DESC, rating DESC"))
      when :rating
        query.order(rating: :desc)
      when :cook_time
        query.order(cook_time_mins: :asc)
      when :prep_time
        query.order(prep_time_mins: :asc)
      end
    end

    def empty_result
      {
        results: [],
        total_count: 0,
        current_page: page_number,
        total_pages: 0
      }
    end
  end
end
