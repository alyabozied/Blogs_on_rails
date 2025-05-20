class PostsController < ApplicationController
  before_action :set_post, only: %i[show update destroy]
  before_action :auth_user

  def index
    posts = Post.all.includes(:comments)
    render json: PostSerializer.new(posts).serializable_hash.to_json,status: :ok
  end
  def show
    render json: PostSerializer.new(@post).serializable_hash.to_json,status: :ok
  end 
  
  def update
    user = current_user
    if @post.user != user
      render json: { error: 'You are not authorized to update this post.' }, status: :unauthorized
    end 
  
    if @post.update(post_params)
      render json: PostSerializer.new(@post).serializable_hash.to_json,status: :ok
    else
      render json: { errors: @post.errors.full_messages }, status: :unprocessable_entity
    end
  end


  def destroy
    user = current_user
    if @post.user != user
      render json: { error: 'You are not authorized to delete this post.' }, status: :unauthorized
    end 

    if @post.destroy
      render json: { message: 'Post deleted successfully.' }, status: :ok
    else
      render json: { errors: @post.errors.full_messages }, status: :unprocessable_entity
    end
  end


  def create 
    tag_list = params[:post][:tag_list]

    
    unless tag_list.is_a?(Array) && tag_list.all? { |id| id.to_s.match?(/\A\d+\z/) }
      render json: { error: 'tag_list must be an array of IDs.' }, status: :bad_request and return
    end

    if tag_list.length == 0 
      render json: {error: 'each post must have at least one tag'}, status: :bad_request and return
    end 

    post = current_user.posts.new(title: params[:post][:title], body: params[:post][:body])

    for tag_id in tag_list
      tag = Tag.find_by(id: tag_id)
      unless tag.nil?
        post_tag = PostTag.create(post: post, tag_id: tag_id)
        if post_tag.save
          post.post_tags << post_tag
        else
          render json: { errors: post_tag.errors.full_messages }, status: :unprocessable_entity and return
        end
      end
    end

    if post.save
      render json: PostSerializer.new(post).serializable_hash.to_json, status: :created
    else
      render json: { errors: post.errors.full_messages }, status: :unprocessable_entity
    end
  end

  private

  def set_post
    @post = Post.find(params[:id])
  end

  def post_params
    params.require(:post).permit(:title, :body ,tag_list: [])
  end
end
