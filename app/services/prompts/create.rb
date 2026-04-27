module Prompts
  class Create
    Result = Struct.new(:success?, :prompt, keyword_init: true)

    def initialize(author:, params:)
      @author = author
      @params = params
    end

    def call
      prompt = Prompt.new(@params.merge(author: @author))
      if prompt.save
        Result.new(success?: true, prompt: prompt)
      else
        Result.new(success?: false, prompt: prompt)
      end
    end
  end
end
