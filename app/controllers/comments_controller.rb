class CommentsController < ApplicationController
  def create
    @prompt = Prompt.find(params[:prompt_id])
    @comment = @prompt.comments.build(comment_params.merge(author: current_user))

    if @comment.save
      CommentsChannel.broadcast_new_comment(@comment)
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to @prompt }
      end
    else
      redirect_to @prompt, alert: "Comment can't be blank."
    end
  end

  private

  def comment_params
    params.require(:comment).permit(:body)
  end
end
