module Prompts
  # Wraps pg_search + tag filtering so the controller stays a one-liner.
  class Search
    def initialize(query:, tag: nil, scope: Prompt.all)
      @query = query.to_s.strip
      @tag = tag.to_s.strip
      @scope = scope
    end

    def call
      relation = @scope
      relation = relation.search_text(@query) if @query.present?
      relation = relation.where("tags ILIKE ?", "%#{@tag}%") if @tag.present?
      relation
    end
  end
end
