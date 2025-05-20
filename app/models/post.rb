class Post < ApplicationRecord
  belongs_to :user
  has_many :comments
  has_many :post_tags
  has_many :tags , through: :post_tags

  def add_tags_to_post(tags)
    for tag in tags
      next if tag.nil?      
      next if post_tags.where(tag_id: tag.id).exists?  
      post_tag = PostTag.create(post: self, tag: tag)
      if post_tag.save
        post_tags << post_tag
      end
    end
  end 

end
