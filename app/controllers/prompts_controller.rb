class PromptsController < ApplicationController
  before_action :set_prompt, only: [:show, :edit, :update, :destroy]

  def index
    @prompts = Prompts::Search.new(query: params[:q]).call.recent.limit(50)
  end

  def show
    @comments = @prompt.comments.chronological.includes(:author)
    @comment = Comment.new
    @test_runs = @prompt.test_runs.recent.includes(:user).limit(5)
  end

  def new
    @prompt = Prompt.new
  end

  def create
    result = Prompts::Create.new(author: current_user, params: prompt_params).call
    if result.success?
      redirect_to result.prompt, notice: "Prompt saved."
    else
      @prompt = result.prompt
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @prompt.update(prompt_params)
      redirect_to @prompt, notice: "Prompt updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @prompt.destroy
    redirect_to prompts_path, notice: "Prompt deleted.", status: :see_other
  end

  private

  def set_prompt
    @prompt = Prompt.find(params[:id])
  end

  def prompt_params
    params.require(:prompt).permit(:title, :body, :tags)
  end
end
