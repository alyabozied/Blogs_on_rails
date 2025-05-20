class CommentsController < ApplicationController
  before_action :auth_user
  before_action :does_comment_belongs_to_user, only: %i[destroy update] 
  before_action :set_comment, only: %i[update destroy]
  before_action :set_post, only: %i[create index]
  before_action :check_comment_params, only: %i[create]

  # Post /posts/:post_id/comments
  def create
    comment = @post.comments.new(comment_params)
    comment.user = current_user
    if comment.save
      render json: CommentSerializer.new(comment).serializable_hash.to_json, status: :created
    else
      render json: { errors: comment.errors.full_messages }, status: :unprocessable_entity
    end
  end 

  # DELETE /comments/:id
  def destroy 
    if @comment.destroy
      render json: { message: 'Comment deleted successfully' }, status: :ok
    else
      render json: { error: 'Failed to delete comment' }, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /comments/:id
  def update 
    if @comment.update(comment_params)
      render json: CommentSerializer.new(@comment).serializable_hash.to_json, status: :ok
    else
      render json: { errors: @comment.errors.full_messages }, status: :unprocessable_entity
    end
  end 
  

  # GET /posts/:post_id/comments
  def index     
    comments = @post.comments.includes(:user)
    render json: CommentSerializer.new(comments).serializable_hash.to_json, status: :ok
  end



  private

  def does_comment_belongs_to_user
    comment = Comment.find(params[:id])
    if comment.user_id != current_user.id
      render json: { error: 'Unauthorized' }, status: :unauthorized
    end 
  end 

  def set_comment
    @comment = Comment.find(params[:id])
    if @comment.nil?
      render json: { error: 'Comment not found' }, status: :not_found
    end
  end

  def comment_params
    params.require(:comment).permit(:body)
  end

  def check_comment_params
    if params[:comment].nil? || params[:comment][:body].blank?
      render json: { error: 'Comment body is required' }, status: :bad_request
    end
  end

  def set_post
    @post = Post.find(params[:post_id])
    if @post.nil?
      render json: { error: 'Post not found' }, status: :not_found
    end
  end

end
