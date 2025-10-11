require 'rails_helper'

RSpec.describe "UserAuths", type: :request do
  describe "POST /users (User Registration)" do
    let(:valid_member_attributes) do
      {
        user: {
          email: 'newmember@example.com',
          password: 'password123',
          password_confirmation: 'password123',
          user_type: 'Member'
        }
      }
    end

    let(:valid_librarian_attributes) do
      {
        user: {
          email: 'newlibrarian@example.com',
          password: 'password123',
          password_confirmation: 'password123',
          user_type: 'Librarian'
        }
      }
    end

    let(:invalid_attributes) do
      {
        user: {
          email: '',
          password: 'short',
          password_confirmation: 'mismatch'
        }
      }
    end

    context "As a new user, I want to register as a Member" do
      it "creates a new Member user with valid attributes" do
        expect {
          post user_registration_path, params: valid_member_attributes, as: :json
        }.to change(User, :count).by(1)

        expect(response).to have_http_status(:success)

        user = User.last
        expect(user.email).to eq('newmember@example.com')
        expect(user.user_type).to eq('Member')
      end

      it "returns a JWT token in the Authorization header" do
        post user_registration_path, params: valid_member_attributes, as: :json

        expect(response.headers['Authorization']).to be_present
        expect(response.headers['Authorization']).to match(/^Bearer .+/)
      end

      it "returns the user information in JSON format" do
        post user_registration_path, params: valid_member_attributes, as: :json

        json_response = JSON.parse(response.body)
        expect(json_response['email']).to eq('newmember@example.com')
        expect(json_response['user_type']).to eq('Member')
      end
    end

    context "As a new user, I want to register as a Librarian" do
      it "creates a new Librarian user with valid attributes" do
        expect {
          post user_registration_path, params: valid_librarian_attributes, as: :json
        }.to change(User, :count).by(1)

        expect(response).to have_http_status(:success)

        user = User.last
        expect(user.email).to eq('newlibrarian@example.com')
        expect(user.user_type).to eq('Librarian')
      end

      it "returns a JWT token in the Authorization header" do
        post user_registration_path, params: valid_librarian_attributes, as: :json

        expect(response.headers['Authorization']).to be_present
        expect(response.headers['Authorization']).to match(/^Bearer .+/)
      end
    end

    context "As a new user with invalid data" do
      it "does not create a user with invalid attributes" do
        expect {
          post user_registration_path, params: invalid_attributes, as: :json
        }.not_to change(User, :count)

        expect(response).to have_http_status(:unprocessable_entity)
      end

      it "returns validation errors in JSON format" do
        post user_registration_path, params: invalid_attributes, as: :json

        json_response = JSON.parse(response.body)
        expect(json_response).to have_key('errors')
      end

      it "does not create a user with missing email" do
        invalid_params = valid_member_attributes.deep_dup
        invalid_params[:user][:email] = ''

        expect {
          post user_registration_path, params: invalid_params, as: :json
        }.not_to change(User, :count)

        expect(response).to have_http_status(:unprocessable_entity)
      end

      it "does not create a user with password too short" do
        invalid_params = valid_member_attributes.deep_dup
        invalid_params[:user][:password] = '12345'
        invalid_params[:user][:password_confirmation] = '12345'

        expect {
          post user_registration_path, params: invalid_params, as: :json
        }.not_to change(User, :count)

        expect(response).to have_http_status(:unprocessable_entity)
      end

      it "does not create a user with mismatched password confirmation" do
        invalid_params = valid_member_attributes.deep_dup
        invalid_params[:user][:password_confirmation] = 'differentpassword'

        expect {
          post user_registration_path, params: invalid_params, as: :json
        }.not_to change(User, :count)

        expect(response).to have_http_status(:unprocessable_entity)
      end

      it "does not create a user with duplicate email" do
        User.create!(email: 'duplicate@example.com', password: 'password123', user_type: 'Member')

        duplicate_params = valid_member_attributes.deep_dup
        duplicate_params[:user][:email] = 'duplicate@example.com'

        expect {
          post user_registration_path, params: duplicate_params, as: :json
        }.not_to change(User, :count)

        expect(response).to have_http_status(:unprocessable_entity)
      end

      it "does not create a user with invalid user_type" do
        invalid_params = valid_member_attributes.deep_dup
        invalid_params[:user][:user_type] = 'Admin'

        expect {
          post user_registration_path, params: invalid_params, as: :json
        }.not_to change(User, :count)

        expect(response).to have_http_status(:unprocessable_entity)
      end
    end
  end

  describe "POST /users/sign_in (User Login)" do
    let!(:member) { User.create!(email: 'member@example.com', password: 'password123', user_type: 'Member') }
    let!(:librarian) { User.create!(email: 'librarian@example.com', password: 'password123', user_type: 'Librarian') }

    let(:valid_member_credentials) do
      {
        user: {
          email: 'member@example.com',
          password: 'password123'
        }
      }
    end

    let(:valid_librarian_credentials) do
      {
        user: {
          email: 'librarian@example.com',
          password: 'password123'
        }
      }
    end

    let(:invalid_credentials) do
      {
        user: {
          email: 'member@example.com',
          password: 'wrongpassword'
        }
      }
    end

    context "As a Member, I want to log in" do
      it "successfully logs in with valid credentials" do
        post user_session_path, params: valid_member_credentials, as: :json

        expect(response).to have_http_status(:success)
      end

      it "returns a JWT token in the Authorization header" do
        post user_session_path, params: valid_member_credentials, as: :json

        expect(response.headers['Authorization']).to be_present
        expect(response.headers['Authorization']).to match(/^Bearer .+/)
      end

      it "returns the user information in JSON format" do
        post user_session_path, params: valid_member_credentials, as: :json

        json_response = JSON.parse(response.body)
        expect(json_response['email']).to eq('member@example.com')
        expect(json_response['user_type']).to eq('Member')
      end

      it "allows authenticated requests after login" do
        post user_session_path, params: valid_member_credentials, as: :json

        auth_token = response.headers['Authorization']

        # Test that the token works for authenticated endpoints
        get books_path, headers: { 'Authorization' => auth_token }, as: :json
        expect(response).to have_http_status(:ok)
      end
    end

    context "As a Librarian, I want to log in" do
      it "successfully logs in with valid credentials" do
        post user_session_path, params: valid_librarian_credentials, as: :json

        expect(response).to have_http_status(:success)
      end

      it "returns a JWT token in the Authorization header" do
        post user_session_path, params: valid_librarian_credentials, as: :json

        expect(response.headers['Authorization']).to be_present
        expect(response.headers['Authorization']).to match(/^Bearer .+/)
      end

      it "returns the user information in JSON format" do
        post user_session_path, params: valid_librarian_credentials, as: :json

        json_response = JSON.parse(response.body)
        expect(json_response['email']).to eq('librarian@example.com')
        expect(json_response['user_type']).to eq('Librarian')
      end
    end

    context "As a user with invalid credentials" do
      it "fails to log in with wrong password" do
        post user_session_path, params: invalid_credentials, as: :json

        expect(response).to have_http_status(:unauthorized)
      end

      it "does not return a JWT token with invalid credentials" do
        post user_session_path, params: invalid_credentials, as: :json

        expect(response.headers['Authorization']).to be_nil
      end

      it "fails to log in with non-existent email" do
        nonexistent_credentials = {
          user: {
            email: 'nonexistent@example.com',
            password: 'password123'
          }
        }

        post user_session_path, params: nonexistent_credentials, as: :json

        expect(response).to have_http_status(:unauthorized)
      end

      it "fails to log in with missing email" do
        missing_email = {
          user: {
            password: 'password123'
          }
        }

        post user_session_path, params: missing_email, as: :json

        expect(response).to have_http_status(:unauthorized)
      end

      it "fails to log in with missing password" do
        missing_password = {
          user: {
            email: 'member@example.com'
          }
        }

        post user_session_path, params: missing_password, as: :json

        expect(response).to have_http_status(:unauthorized)
      end
    end
  end

  describe "DELETE /users/sign_out (User Logout)" do
    let!(:member) { User.create!(email: 'member@example.com', password: 'password123', user_type: 'Member') }

    context "As an authenticated user, I want to log out" do
      it "successfully logs out with valid JWT token" do
        # First, log in to get a token
        post user_session_path, params: {
          user: {
            email: 'member@example.com',
            password: 'password123'
          }
        }, as: :json

        auth_token = response.headers['Authorization']

        # Then log out
        delete destroy_user_session_path, headers: { 'Authorization' => auth_token }, as: :json

        expect(response).to have_http_status(:success)
      end

      it "invalidates the JWT token after logout (JTI revocation)" do
        # First, log in to get a token
        post user_session_path, params: {
          user: {
            email: 'member@example.com',
            password: 'password123'
          }
        }, as: :json

        auth_token = response.headers['Authorization']
        old_jti = member.reload.jti

        # Log out
        delete destroy_user_session_path, headers: { 'Authorization' => auth_token }, as: :json

        # Verify JTI has changed (token is invalidated)
        new_jti = member.reload.jti
        expect(new_jti).not_to eq(old_jti)

        # Verify the old token no longer works
        get books_path, headers: { 'Authorization' => auth_token }, as: :json
        expect(response).to have_http_status(:unauthorized)
      end
    end

    context "As an unauthenticated user" do
      it "fails to log out without authentication" do
        delete destroy_user_session_path, as: :json

        expect(response).to have_http_status(:unauthorized)
      end

      it "fails to log out with invalid JWT token" do
        delete destroy_user_session_path, headers: { 'Authorization' => 'Bearer invalid.token.here' }, as: :json

        expect(response).to have_http_status(:unauthorized)
      end
    end
  end

  describe "JWT Token Validation" do
    let!(:member) { User.create!(email: 'member@example.com', password: 'password123', user_type: 'Member') }
    let!(:librarian) { User.create!(email: 'librarian@example.com', password: 'password123', user_type: 'Librarian') }

    context "As an authenticated user with valid JWT" do
      it "allows access to protected endpoints with valid token" do
        # Log in to get token
        post user_session_path, params: {
          user: {
            email: 'member@example.com',
            password: 'password123'
          }
        }, as: :json

        auth_token = response.headers['Authorization']

        # Access protected endpoint
        get books_path, headers: { 'Authorization' => auth_token }, as: :json
        expect(response).to have_http_status(:ok)
      end

      it "maintains user context across requests" do
        # Log in as member
        post user_session_path, params: {
          user: {
            email: 'member@example.com',
            password: 'password123'
          }
        }, as: :json

        member_token = response.headers['Authorization']

        # Create a book (should fail - not a librarian)
        post books_path,
             params: { book: { title: 'Test', author: 'Author', genre: 'Fiction', isbn: '123', total_copies: 1 } },
             headers: { 'Authorization' => member_token },
             as: :json
        expect(response).to have_http_status(:forbidden)

        # Log in as librarian
        post user_session_path, params: {
          user: {
            email: 'librarian@example.com',
            password: 'password123'
          }
        }, as: :json

        librarian_token = response.headers['Authorization']

        # Create a book (should succeed - is a librarian)
        post books_path,
             params: { book: { title: 'Test', author: 'Author', genre: 'Fiction', isbn: '123', total_copies: 1 } },
             headers: { 'Authorization' => librarian_token },
             as: :json
        expect(response).to have_http_status(:created)
      end
    end

    context "As a user with invalid or missing JWT" do
      it "denies access to protected endpoints without token" do
        get books_path, as: :json
        expect(response).to have_http_status(:forbidden)
      end

      it "denies access with malformed token" do
        get books_path, headers: { 'Authorization' => 'Bearer malformed.token' }, as: :json
        expect(response).to have_http_status(:unauthorized)
      end

      it "denies access with missing 'Bearer' prefix" do
        # Log in to get a valid token
        post user_session_path, params: {
          user: {
            email: 'member@example.com',
            password: 'password123'
          }
        }, as: :json

        auth_token = response.headers['Authorization'].gsub('Bearer ', '')

        # Try to use token without Bearer prefix
        get books_path, headers: { 'Authorization' => auth_token }, as: :json
        expect(response).to have_http_status(:unauthorized)
      end

      it "denies access with empty Authorization header" do
        get books_path, headers: { 'Authorization' => '' }, as: :json
        expect(response).to have_http_status(:unauthorized)
      end
    end

    context "Token persistence and user information" do
      it "token includes correct user information" do
        # Log in
        post user_session_path, params: {
          user: {
            email: 'member@example.com',
            password: 'password123'
          }
        }, as: :json

        auth_token = response.headers['Authorization']

        # The token should authenticate us as the correct user
        # We can verify this by checking who the current_user is in subsequent requests
        Book.create!(title: 'Test Book', author: 'Author', genre: 'Fiction', isbn: '123', total_copies: 5)

        post book_borrowings_path(Book.last), headers: { 'Authorization' => auth_token }, as: :json

        borrowing = Borrowing.last
        expect(borrowing.user).to eq(member)
      end
    end
  end
end
