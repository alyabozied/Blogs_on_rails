class TagsController < ApplicationController
  before_action :auth_user
  def create
    tag = Tag.create(tag_params)
    if tag.save
      render json: TagSerializer.new(tag).serializable_hash.to_json, status: :created
    else
      render json: { errors: tag.errors.full_messages }, status: :unprocessable_entity
    end

  end 
  
  def index
    tags = Tag.all
    render json: TagSerializer.new(tags).serializable_hash.to_json, status: :ok
  end

  def tag_params
    params.require(:tag).permit(:name)
  end
end
