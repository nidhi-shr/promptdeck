class PromptIndexerJob < ApplicationJob
  queue_as :default

  def perform(prompt_id)
    prompt = Prompt.find_by(id: prompt_id)
    return if prompt.nil?

    body = prompt.body.to_s
    word_count = body.scan(/\S+/).size
    char_count = body.length

    return if prompt.word_count == word_count && prompt.char_count == char_count

    prompt.update_columns(word_count: word_count, char_count: char_count)
  end
end
