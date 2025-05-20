class CommentsController < ApplicationController
  before_action :auth_user

  def create
    post = Post.find(params[:post_id])
    comment = post.comments.new(comment_params)
    comment.user = current_user

    if comment.save
      render json: CommentSerializer.new(comment).serializable_hash.to_json, status: :created
    else
      render json: { errors: comment.errors.full_messages }, status: :unprocessable_entity
    end
  end 

  def comment_params
    params.require(:comment).permit(:body)
  end

end
