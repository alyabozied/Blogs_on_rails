require "rails_helper"

RSpec.describe "Posts" , type: :request do

  include Devise::Test::IntegrationHelpers

  let(:user) {User.create!(email: "alyabozied22@gmail.com" , password: "password" , image: "https://example.com/image.jpg" , username:"alyabozied")}
  let(:second_user) {User.create!(email: "aly@gmail.com" , password: "password" , image: "https://example.com/image.jpg" , username:"aly")}
  let(:tag) {Tag.create!(name: "tag1")}
  let(:dummy_post) { Post.create!(title: "My First Post", body: "This is the content of the post.", user: user) }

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

  describe "POST /posts" do
    it "creates a post without tags" do
      headers = auth_headers(user)

      post_params = {
        post: {
          title: "My First Post",
          body: "This is the content of the post.",
          tag_list: []
        }
      }

      post "/posts", params: post_params.to_json , headers: headers

      expect(response).to have_http_status(:bad_request)
      
    end
  end

  describe "POST /posts" do
    it "creates a post without body" do
      headers = auth_headers(user)

      post_params = {
        post: {
          title: "My First Post",
          tag_list: []
        }
      }

      post "/posts", params: post_params.to_json , headers: headers

      expect(response).to have_http_status(:bad_request)
      
    end
  end


  describe "POST /posts" do
    it "creates a post without title" do
      headers = auth_headers(user)

      post_params = {
        post: {
          body: "My First Post",
          tag_list: []
        }
      }

      post "/posts", params: post_params.to_json , headers: headers

      expect(response).to have_http_status(:bad_request)
      
    end
  end

  describe "POST /posts" do
    it "creates a post" do
      headers = auth_headers(user)

      post_params = {
        post: {
          title: "My First Post",
          body: "This is the content of the post.",
          tag_list: [tag.id]
        }
      }

      post "/posts", params: post_params.to_json , headers: headers

      expect(response).to have_http_status(:created)
        
      json = JSON.parse(response.body)
    end
  end

      
  describe "GET /posts" do  
    it "returns all posts" do
      headers = auth_headers(user)

      get "/posts", headers: headers
      expect(response).to have_http_status(:ok)      
      json = JSON.parse(response.body)      
      expect(json["data"]).to be_an(Array)
    end
  end

  describe "GET /posts" do  
    it "do not return all posts if you are not authorized" do
    
      get "/posts"
      expect(response).to have_http_status(:unauthorized)
    end
  end


  describe "GET /posts/:id" do
    it "returns a post" do
      headers = auth_headers(user)

      get "/posts/#{dummy_post.id}", headers: headers

      expect(response).to have_http_status(:ok)
      
      json = JSON.parse(response.body)
      expect(json["data"]["id"]).to eq(dummy_post.id.to_s)
      expect(json["data"]["attributes"]["title"]).to eq(dummy_post.title)
      expect(json["data"]["attributes"]["body"]).to eq(dummy_post.body)
    end
  end

  describe "PATCH /posts/:id" do
    it "updates a post by another user" do
      headers = auth_headers(second_user)

      post_params = {
        post: {
          title: "My First Post",
          body: "This is the content of the post.",
          tag_list: [tag.id]
        } 
      }
      patch "/posts/#{dummy_post.id}", params: post_params.to_json , headers: headers

      expect(response).to have_http_status(:unauthorized)
    end
  end

  describe "PATCH /posts/:id" do
    it "updates a post by original user" do
      headers = auth_headers(second_user)

      post_params = {
        post: {
          title: "My First Post",
          body: "This is the content of the post.",
          tag_list: [tag.id]
        } 
      }
      patch "/posts/#{dummy_post.id}", params: post_params.to_json , headers: headers

      expect(response).to have_http_status(:unauthorized)
      post = Post.find(dummy_post.id)
      json = JSON.parse(response.body)
      expect(post.title).to eq(post_params[:post][:title])
      expect(post.body).to eq(post_params[:post][:body])
    end
  end

  describe "DELETE /posts/:id" do
    it "deletes a post by another user" do
      headers = auth_headers(second_user)

      delete "/posts/#{dummy_post.id}", headers: headers

      expect(response).to have_http_status(:unauthorized)
      expect(Post.exists?(dummy_post.id)).to be_truthy
    end
  end
  
  describe "DELETE /posts/:id" do
    it "deletes a post by original user" do
      headers = auth_headers(user)
      
      delete "/posts/#{dummy_post.id}", headers: headers
      
      expect(response).to have_http_status(:ok)
      expect(Post.exists?(dummy_post.id)).to be_falsey
    end
  end


end
