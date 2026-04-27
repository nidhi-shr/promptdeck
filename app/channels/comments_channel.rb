class CommentsChannel < ApplicationCable::Channel
  def subscribed
    prompt = Prompt.find_by(id: params[:prompt_id])
    if prompt
      stream_for prompt
    else
      reject
    end
  end

  def self.broadcast_new_comment(comment)
    Turbo::StreamsChannel.broadcast_append_to(
      "prompt_#{comment.prompt_id}_comments",
      target: "comments",
      partial: "comments/comment",
      locals: { comment: comment }
    )
  end
end
