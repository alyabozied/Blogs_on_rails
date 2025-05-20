class PostsController < ApplicationController
  before_action :set_post, only: %i[show update destroy]
  before_action :auth_user
  before_action :does_post_belongs_to_user, only: [:destroy, :update]

  # GET /posts
  def index
    posts = Post.all.includes(:comments)
    render json: PostSerializer.new(posts).serializable_hash.to_json,status: :ok
  end

  # GET /posts/:id
  def show
    render json: PostSerializer.new(@post).serializable_hash.to_json,status: :ok
  end 
  
  # PATCH/PUT /posts/:id
  def update
    post_data = post_params
    tags = Tag.where(id: post_data[:tag_list])
    @post.add_tags_to_post(tags)
    

    if @post.update(post_params)
      render json: PostSerializer.new(@post).serializable_hash.to_json,status: :ok
    else
      render json: { errors: @post.errors.full_messages }, status: :unprocessable_entity
    end
  end

  # DELETE /posts/:id
  def destroy
    if @post.destroy
      render json: { message: 'Post deleted successfully.' }, status: :ok
    else
      render json: { errors: @post.errors.full_messages }, status: :unprocessable_entity
    end
  end

  # POST /posts
  def create 
    post_data = post_params
    tag_list = post_data[:tag_list]
    
    unless tag_list.is_a?(Array) && tag_list.all? { |id| id.to_s.match?(/\A\d+\z/) }
      render json: { error: 'tag_list must be an array of IDs.' }, status: :bad_request and return
    end

    if tag_list.length == 0 
      render json: {error: 'each post must have at least one tag'}, status: :bad_request and return
    end 

    post = current_user.posts.new(title: post_data[:title], body: post_data[:body])
    tags = Tag.where(id: tag_list)
    post.add_tags_to_post(tags)
    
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

  def does_post_belongs_to_user
    post = Post.find(params[:id])
    if post.user_id != current_user.id
      render json: { error: 'you can delete posts not owned by you' }, status: :unauthorized
    end 
  end
  

end
