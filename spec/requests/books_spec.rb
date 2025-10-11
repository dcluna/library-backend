require 'rails_helper'

RSpec.describe "Books", type: :request do
  let(:librarian) { User.create!(email: 'librarian@example.com', password: 'password123', user_type: 'Librarian') }
  let(:member) { User.create!(email: 'member@example.com', password: 'password123', user_type: 'Member') }

  # Sample book attributes
  let(:valid_book_attributes) do
    {
      title: 'The Great Gatsby',
      author: 'F. Scott Fitzgerald',
      genre: 'Fiction',
      isbn: '978-0-7432-7356-5',
      total_copies: 5
    }
  end

  let(:invalid_book_attributes) do
    {
      title: '',
      author: '',
      genre: '',
      isbn: '',
      total_copies: nil
    }
  end

  describe "POST /books" do
    context "As a Librarian, I want to be able to add a new book" do
      let(:auth_headers) { { headers: devise_jwt_headers(librarian) } }

      it "creates a new book with valid attributes" do
        expect {
          post books_path, params: { book: valid_book_attributes }, **auth_headers, as: :json
        }.to change(Book, :count).by(1)

        expect(response).to have_http_status(:created)

        book = Book.last
        expect(book.title).to eq('The Great Gatsby')
        expect(book.author).to eq('F. Scott Fitzgerald')
        expect(book.genre).to eq('Fiction')
        expect(book.isbn).to eq('978-0-7432-7356-5')
        expect(book.total_copies).to eq(5)
      end

      it "returns the created book in JSON format" do
        post books_path, params: { book: valid_book_attributes }, **auth_headers, as: :json

        json_response = JSON.parse(response.body)
        expect(json_response['title']).to eq('The Great Gatsby')
        expect(json_response['author']).to eq('F. Scott Fitzgerald')
      end

      it "does not create a book with invalid attributes" do
        expect {
          post books_path, params: { book: invalid_book_attributes }, **auth_headers, as: :json
        }.not_to change(Book, :count)

        expect(response).to have_http_status(:unprocessable_entity)
      end
    end

    context "As a Member, I should not be able to add a new book" do
      let(:auth_headers) { { headers: devise_jwt_headers(member) } }

      it "denies access when trying to create a book", openapi: { tags: [ 'Error' ] } do
        expect {
          post books_path, params: { book: valid_book_attributes }, **auth_headers, as: :json
        }.not_to change(Book, :count)

        expect(response).to have_http_status(:unauthorized)
      end
    end

    context "As an unauthenticated user, I should not be able to add a book" do
      it "redirects to login when not authenticated" do
        expect {
          post books_path, params: { book: valid_book_attributes }, as: :json
        }.not_to change(Book, :count)

        expect(response).to have_http_status(:unauthorized)
      end
    end
  end

  describe "PATCH/PUT /books/:id" do
    let!(:book) { Book.create!(valid_book_attributes) }
    let(:updated_attributes) { { title: 'The Great Gatsby (Updated)', total_copies: 10 } }

    context "As a Librarian, I want to be able to edit book details" do
      let(:auth_headers) { { headers: devise_jwt_headers(librarian) } }

      it "updates the book with valid attributes" do
        patch book_path(book), params: { book: updated_attributes }, **auth_headers, as: :json

        expect(response).to have_http_status(:ok)

        book.reload
        expect(book.title).to eq('The Great Gatsby (Updated)')
        expect(book.total_copies).to eq(10)
      end

      it "returns the updated book in JSON format" do
        patch book_path(book), params: { book: updated_attributes }, **auth_headers, as: :json

        json_response = JSON.parse(response.body)
        expect(json_response['title']).to eq('The Great Gatsby (Updated)')
      end

      it "does not update the book with invalid attributes" do
        patch book_path(book), params: { book: { title: '' } }, **auth_headers, as: :json

        expect(response).to have_http_status(:unprocessable_entity)

        book.reload
        expect(book.title).to eq('The Great Gatsby')
      end

      it "returns 404 for non-existent book" do
        patch book_path(id: 99999), params: { book: updated_attributes }, **auth_headers, as: :json

        expect(response).to have_http_status(:not_found)
      end
    end

    context "As a Member, I should not be able to edit book details" do
      let(:auth_headers) { { headers: devise_jwt_headers(member) } }

      it "denies access when trying to update a book" do
        patch book_path(book), params: { book: updated_attributes }, **auth_headers, as: :json

        expect(response).to have_http_status(:unauthorized)

        book.reload
        expect(book.title).to eq('The Great Gatsby')
      end
    end

    context "As an unauthenticated user, I should not be able to edit a book" do
      it "redirects to login when not authenticated" do
        patch book_path(book), params: { book: updated_attributes }, as: :json

        expect(response).to have_http_status(:unauthorized)
      end
    end
  end

  describe "DELETE /books/:id" do
    let!(:book) { Book.create!(valid_book_attributes) }

    context "As a Librarian, I want to be able to delete book details" do
      let(:auth_headers) { { headers: devise_jwt_headers(librarian) } }

      it "deletes the book" do
        expect {
          delete book_path(book), **auth_headers, as: :json
        }.to change(Book, :count).by(-1)

        expect(response).to have_http_status(:no_content)
      end

      it "returns 404 for non-existent book" do
        delete book_path(id: 99999), **auth_headers, as: :json

        expect(response).to have_http_status(:not_found)
      end
    end

    context "As a Member, I should not be able to delete book details" do
      let(:auth_headers) { { headers: devise_jwt_headers(member) } }

      it "denies access when trying to delete a book" do
        expect {
          delete book_path(book), **auth_headers, as: :json
        }.not_to change(Book, :count)

        expect(response).to have_http_status(:unauthorized)
      end
    end

    context "As an unauthenticated user, I should not be able to delete a book" do
      it "redirects to login when not authenticated" do
        expect {
          delete book_path(book), as: :json
        }.not_to change(Book, :count)

        expect(response).to have_http_status(:unauthorized)
      end
    end
  end

  describe "GET /books/search" do
    before do
      Book.create!(title: 'The Great Gatsby', author: 'F. Scott Fitzgerald', genre: 'Fiction', isbn: '978-0-7432-7356-5', total_copies: 5)
      Book.create!(title: '1984', author: 'George Orwell', genre: 'Dystopian', isbn: '978-0-452-28423-4', total_copies: 3)
      Book.create!(title: 'To Kill a Mockingbird', author: 'Harper Lee', genre: 'Fiction', isbn: '978-0-06-112008-4', total_copies: 7)
      Book.create!(title: 'The Catcher in the Rye', author: 'J.D. Salinger', genre: 'Fiction', isbn: '978-0-316-76948-0', total_copies: 4)
    end

    context "As any user, I want to be able to search for books by title" do
      it "returns books matching the title search (librarian)" do
        get search_books_path, params: { query: 'Gatsby', search_by: 'title' }, headers: devise_jwt_headers(librarian), as: :json

        expect(response).to have_http_status(:ok)

        json_response = JSON.parse(response.body)
        expect(json_response.length).to eq(1)
        expect(json_response.first['title']).to eq('The Great Gatsby')
      end

      it "returns books matching the title search (member)" do
        get search_books_path, params: { query: 'The', search_by: 'title' }, headers: devise_jwt_headers(member), as: :json

        expect(response).to have_http_status(:ok)

        json_response = JSON.parse(response.body)
        expect(json_response.length).to be >= 2
      end

      it "returns books matching the title search (unauthenticated)" do
        get search_books_path, params: { query: 'Mockingbird', search_by: 'title' }, as: :json

        expect(response).to have_http_status(:ok)

        json_response = JSON.parse(response.body)
        expect(json_response.length).to eq(1)
        expect(json_response.first['title']).to eq('To Kill a Mockingbird')
      end
    end

    context "As any user, I want to be able to search for books by author" do
      it "returns books by the specified author" do
        get search_books_path, params: { query: 'Orwell', search_by: 'author' }, as: :json

        expect(response).to have_http_status(:ok)

        json_response = JSON.parse(response.body)
        expect(json_response.length).to eq(1)
        expect(json_response.first['author']).to eq('George Orwell')
      end

      it "performs case-insensitive search" do
        get search_books_path, params: { query: 'fitzgerald', search_by: 'author' }, as: :json

        expect(response).to have_http_status(:ok)

        json_response = JSON.parse(response.body)
        expect(json_response.length).to eq(1)
        expect(json_response.first['author']).to eq('F. Scott Fitzgerald')
      end
    end

    context "As any user, I want to be able to search for books by genre" do
      it "returns all books in the Fiction genre" do
        get search_books_path, params: { query: 'Fiction', search_by: 'genre' }, as: :json

        expect(response).to have_http_status(:ok)

        json_response = JSON.parse(response.body)
        expect(json_response.length).to eq(3)
        expect(json_response.map { |b| b['genre'] }.uniq).to eq([ 'Fiction' ])
      end

      it "returns books in the Dystopian genre" do
        get search_books_path, params: { query: 'Dystopian', search_by: 'genre' }, as: :json

        expect(response).to have_http_status(:ok)

        json_response = JSON.parse(response.body)
        expect(json_response.length).to eq(1)
        expect(json_response.first['genre']).to eq('Dystopian')
      end
    end

    context "As any user searching with no results" do
      it "returns an empty array when no books match" do
        get search_books_path, params: { query: 'Nonexistent Book', search_by: 'title' }, as: :json

        expect(response).to have_http_status(:ok)

        json_response = JSON.parse(response.body)
        expect(json_response).to eq([])
      end
    end

    context "As any user searching without query parameter" do
      it "returns no books when no search query is provided" do
        get search_books_path, as: :json

        expect(response).to have_http_status(:ok)

        json_response = JSON.parse(response.body)
        expect(json_response.length).to eq(0)
      end
    end
  end

  describe "GET /books" do
    before do
      Book.create!(title: 'Book 1', author: 'Author 1', genre: 'Genre 1', isbn: '978-0-111-11111-1', total_copies: 1)
      Book.create!(title: 'Book 2', author: 'Author 2', genre: 'Genre 2', isbn: '978-0-222-22222-2', total_copies: 2)
    end

    context "As any user, I want to be able to view all books" do
      it "returns all books (authenticated)" do
        get books_path, headers: devise_jwt_headers(librarian)

        expect(response).to have_http_status(:ok)

        json_response = JSON.parse(response.body)
        expect(json_response.length).to eq(2)
      end

      it "returns all books (unauthenticated)" do
        get books_path, as: :json

        expect(response).to have_http_status(:unauthorized)
      end
    end
  end

  describe "GET /books/:id" do
    let!(:book) { Book.create!(valid_book_attributes) }

    context "As any user, I want to be able to view a specific book" do
      it "returns the book details (authenticated)" do
        get book_path(book), headers: devise_jwt_headers(member), as: :json

        expect(response).to have_http_status(:ok)

        json_response = JSON.parse(response.body)
        expect(json_response['title']).to eq('The Great Gatsby')
        expect(json_response['author']).to eq('F. Scott Fitzgerald')
      end

      it "returns the book details (unauthenticated)" do
        get book_path(book), as: :json

        expect(response).to have_http_status(:unauthorized)
      end

      it "returns 404 for non-existent book" do
        get book_path(id: 99999), as: :json

        expect(response).to have_http_status(:not_found)
      end
    end
  end
end
