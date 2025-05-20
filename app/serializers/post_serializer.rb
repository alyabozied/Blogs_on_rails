class PostSerializer
  include JSONAPI::Serializer
  attributes :title, :body
  attribute :comments do |object|
    object.comments.map do |comment|
      {
        id: comment.id,
        body: comment.body,
        user_id: comment.user_id
      }
    end
  end
  attribute :tags do |object|
    object.tags.map do |tag|
      {
        id: tag.id,
        name: tag.name
     }
    end
  end
  attribute :user do |object|
    {
      id: object.user.id,
      name: object.user.username
    }
  end
end
