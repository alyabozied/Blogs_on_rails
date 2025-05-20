require "rails_helper"

RSpec.describe "Posts" , type: :request do

  include Devise::Test::IntegrationHelpers

  let(:user) {User.create!(email: "alyabozied22@gmail.com" , password: "password" , image: "https://example.com/image.jpg" , username:"alyabozied")}
  let(:second_user) {User.create!(email: "aly@gmail.com" , password: "password" , image: "https://example.com/image.jpg" , username:"aly")}
  let(:tag) {Tag.create!(name: "tag1")}
  let(:dummy_post) { Post.create!(title: "My First Post", body: "This is the content of the post.", user: user) }
  let(:comment) { Comment.create!(body: "This is a comment", user: user, post: dummy_post) }


  def auth_headers(user)
    post "/login", params: {
      user: {
        email: user.email,
        password: "password"
      }
    }
    expect(response).to have_http_status(:ok)

    token = response.headers['Authorization']
    { 'Authorization' => token, 'Content-Type' => 'application/json' }
  end

  describe "POST /posts/post_id/comments" do
    it "creates a comment without body" do
      headers = auth_headers(user)

      comment_params = {
        comment: {
          
        }
      }

      post "/posts/#{dummy_post.id}/comments", params: comment_params.to_json , headers: headers

      expect(response).to have_http_status(:bad_request)
      
    end
  end


  describe "POST /posts/post_id/comments" do
    it "creates a comment with invalid fields" do
      headers = auth_headers(user)

      comment_params = {
        comment: {
          title: "this is a title ",
        }
      }

      post "/posts/#{dummy_post.id}/comments", params: comment_params.to_json , headers: headers
      
      expect(response).to have_http_status(:bad_request)
      
    end
  end


  
  describe "POST /posts/post_id/comments" do
    it "creates a comment" do
      headers = auth_headers(user)

      comment_params = {
        comment: {
          body: "This is the content of the post.",
          
        }
      }

      post "/posts/#{dummy_post.id}/comments", params: comment_params.to_json , headers: headers
      
      expect(response).to have_http_status(:created)

    end
  end

      
  describe "GET /posts/post_id/comments" do  
    it "returns all comments on a post" do
      headers = auth_headers(user)


      get "/posts/#{dummy_post.id}/comments", headers: headers

      expect(response).to have_http_status(:ok)
      
      json = JSON.parse(response.body)
      
      expect(json["data"]).to be_an(Array)
    end
  end


  describe "PATCH /comments/:id" do
    it "updates a comment by another user" do
      headers = auth_headers(second_user)

      comment_params = {
        comment: {
          body: "Comment updated",
          
        } 
      }
      patch "/comments/#{comment.id}", params: comment_params.to_json , headers: headers

      expect(response).to have_http_status(:unauthorized)
    end
  end


  describe "PATCH /comments/:id" do
    it "updates a comment by original user" do
      headers = auth_headers(user)

      comment_params = {
        comment: {
          body: "Comment updated",
          
        } 
      }
      
      patch "/comments/#{comment.id}", params: comment_params.to_json , headers: headers

      expect(response).to have_http_status(:ok)
      updated_comment = Comment.find(comment.id)
      expect(updated_comment.body).to eq(comment_params[:comment][:body])
    end
  end

  
  describe "DELETE /comments/:id" do
    it "deletes a comment by another user" do
      headers = auth_headers(second_user)

      delete "/comments/#{comment.id}", headers: headers

      expect(response).to have_http_status(:unauthorized)
      expect(Comment.exists?(comment.id)).to be_truthy
    end
  end
  
  describe "DELETE /comments/:id" do
    it "deletes a comment by original user" do
      headers = auth_headers(user)
      
      delete "/comments/#{comment.id}", headers: headers
      
      expect(response).to have_http_status(:ok)
      expect(Comment.exists?(comment.id)).to be_falsey
    end
  end


end
