class TagsController < ApplicationController
  before_action :auth_user

  # POST /tags
  def create
    tag = Tag.create(tag_params)
    if tag.save
      render json: TagSerializer.new(tag).serializable_hash.to_json, status: :created
    else
      render json: { errors: tag.errors.full_messages }, status: :unprocessable_entity
    end

  end 
  
  # GET /tags
  def index
    tags = Tag.all
    render json: TagSerializer.new(tags).serializable_hash.to_json, status: :ok
  end


  # DELETE /tags/:id
  def destroy
    tag = Tag.find(params[:id])
    if tag.nil?
      render json: { error: 'Tag not found' }, status: :not_found
    end
    if tag.destroy
      render json: { message: 'Tag deleted successfully.' }, status: :ok
    else
      render json: { errors: tag.errors.full_messages }, status: :unprocessable_entity
    end
  end


  private 

  def tag_params
    params.require(:tag).permit(:name)
  end
end
