require 'rails_helper'

RSpec.describe "Borrowings", type: :request do
  include ActiveSupport::Testing::TimeHelpers

  let(:librarian) { User.create!(email: 'librarian@example.com', password: 'password123', user_type: 'Librarian') }
  let(:member) { User.create!(email: 'member@example.com', password: 'password123', user_type: 'Member') }
  let(:another_member) { User.create!(email: 'member2@example.com', password: 'password123', user_type: 'Member') }

  let(:book) do
    Book.create!(
      title: 'The Great Gatsby',
      author: 'F. Scott Fitzgerald',
      genre: 'Fiction',
      isbn: '978-0-7432-7356-5',
      total_copies: 2
    )
  end

  let(:unavailable_book) do
    Book.create!(
      title: '1984',
      author: 'George Orwell',
      genre: 'Dystopian',
      isbn: '978-0-452-28423-4',
      total_copies: 1
    )
  end

  describe "POST /books/:book_id/borrowings (CREATE - Borrow)" do
    context "As a Member, I want to be able to borrow an available book" do
      let(:auth_headers) { { headers: devise_jwt_headers(member) } }

      it "creates a borrowing in the database" do
        expect {
          post book_borrowings_path(book), **auth_headers
        }.to change(Borrowing, :count).by(1)

        expect(response).to have_http_status(:created)
      end

      it "sets the borrowed_at timestamp to current time" do
        freeze_time do
          post book_borrowings_path(book), **auth_headers

          borrowing = Borrowing.last
          expect(borrowing.borrowed_at).to be_within(1.second).of(Time.current)
        end
      end

      it "sets the due_at timestamp to 2 weeks from borrowed_at" do
        freeze_time do
          post book_borrowings_path(book), **auth_headers

          borrowing = Borrowing.last
          expect(borrowing.due_at).to be_within(1.second).of(2.weeks.from_now)
        end
      end

      it "associates the borrowing with the current user" do
        post book_borrowings_path(book), **auth_headers

        borrowing = Borrowing.last
        expect(borrowing.user_id).to eq(member.id)
      end

      it "associates the borrowing with the specified book" do
        post book_borrowings_path(book), **auth_headers

        borrowing = Borrowing.last
        expect(borrowing.book_id).to eq(book.id)
      end

      it "returns the borrowing details in JSON format" do
        post book_borrowings_path(book), **auth_headers

        json_response = JSON.parse(response.body)
        expect(json_response).to have_key('borrowing')
        expect(json_response).to have_key('book')
        expect(json_response).to have_key('message')
      end

      it "sets returned_at to nil (not returned yet)" do
        post book_borrowings_path(book), **auth_headers

        borrowing = Borrowing.last
        expect(borrowing.returned_at).to be_nil
      end
    end

    context "As a Member, I should not be able to borrow the same book multiple times" do
      let(:auth_headers) { { headers: devise_jwt_headers(member) } }

      it "prevents borrowing when user already has an active borrowing for the book" do
        # First borrowing succeeds
        post book_borrowings_path(book), **auth_headers
        expect(response).to have_http_status(:created)

        # Second borrowing fails
        expect {
          post book_borrowings_path(book), **auth_headers
        }.not_to change(Borrowing, :count)

        expect(response).to have_http_status(:unprocessable_entity)
        json_response = JSON.parse(response.body)
        expect(json_response).to match(
                                   hash_including(
                                     'errors' => hash_including(
                                       'book_id' => [ 'is already borrowed and not returned' ]
                                     )
                                   )
                                 )
      end

      it "allows borrowing the same book after returning it" do
        # First borrowing
        post book_borrowings_path(book), **auth_headers
        borrowing = Borrowing.last

        # Return the book
        borrowing.update!(returned_at: Time.current)

        # Second borrowing should succeed
        expect {
          post book_borrowings_path(book), **auth_headers
        }.to change(Borrowing, :count).by(1)

        expect(response).to have_http_status(:created)
      end
    end

    context "As a Member, I should not be able to borrow a book that is not available" do
      let(:auth_headers) { { headers: devise_jwt_headers(member) } }

      before do
        # Make the book unavailable by having another user borrow all copies
        unavailable_book.update!(total_copies: 1)
        Borrowing.create!(
          user: another_member,
          book: unavailable_book,
          borrowed_at: Time.current,
          due_at: 2.weeks.from_now
        )
      end

      it "prevents borrowing when no copies are available" do
        expect {
          post book_borrowings_path(unavailable_book), **auth_headers
        }.not_to change(Borrowing, :count)

        expect(response).to have_http_status(:unprocessable_entity)
        json_response = JSON.parse(response.body)
        expect(json_response['error']).to match(/not available/i)
      end
    end

    context "As a Member, I can borrow a book if at least one copy is available" do
      let(:auth_headers) { { headers: devise_jwt_headers(member) } }

      it "allows borrowing when some copies are available" do
        # Book has 2 copies, another member borrows 1
        book.update!(total_copies: 2)
        Borrowing.create!(
          user: another_member,
          book: book,
          borrowed_at: Time.current,
          due_at: 2.weeks.from_now
        )

        expect {
          post book_borrowings_path(book), **auth_headers
        }.to change(Borrowing, :count).by(1)

        expect(response).to have_http_status(:created)
      end
    end

    context "As a Librarian, I want to be able to borrow books too" do
      let(:auth_headers) { { headers: devise_jwt_headers(librarian) } }

      it "allows librarians to borrow books" do
        expect {
          post book_borrowings_path(book), **auth_headers
        }.to change(Borrowing, :count).by(1)

        expect(response).to have_http_status(:created)
      end
    end

    context "As an unauthenticated user, I should not be able to borrow a book" do
      it "denies access when not authenticated" do
        expect {
          post book_borrowings_path(book), as: :json
        }.not_to change(Borrowing, :count)

        expect(response).to have_http_status(:unauthorized)
      end
    end

    context "When the book does not exist" do
      let(:auth_headers) { { headers: devise_jwt_headers(member) } }

      it "returns 404 not found" do
        expect {
          post book_borrowings_path(book_id: 99999), **auth_headers
        }.not_to change(Borrowing, :count)

        expect(response).to have_http_status(:not_found)
      end
    end
  end

  describe "DELETE /books/:book_id/borrowings/:id (DELETE - Return)" do
    let!(:active_borrowing) do
      Borrowing.create!(
        user: member,
        book: book,
        borrowed_at: 1.week.ago,
        due_at: 1.week.from_now
      )
    end

    context "As a Librarian, I want to be able to mark a book as returned" do
      let(:auth_headers) { { headers: devise_jwt_headers(librarian) } }

      it "does not delete the borrowing from the database" do
        expect {
          delete book_borrowing_path(book, active_borrowing), **auth_headers
        }.not_to change(Borrowing, :count)

        expect(response).to have_http_status(:ok)
      end

      it "updates the returned_at timestamp to current time" do
        freeze_time do
          delete book_borrowing_path(book, active_borrowing), **auth_headers

          active_borrowing.reload
          expect(active_borrowing.returned_at).to be_within(1.second).of(Time.current)
        end
      end

      it "returns the borrowing details in JSON format" do
        delete book_borrowing_path(book, active_borrowing), **auth_headers

        json_response = JSON.parse(response.body)
        expect(json_response).to have_key('borrowing')
        expect(json_response).to have_key('book')
        expect(json_response).to have_key('message')
        expect(json_response['borrowing']['returned_at']).not_to be_nil
      end

      it "preserves the original borrowed_at and due_at timestamps" do
        original_borrowed_at = active_borrowing.borrowed_at
        original_due_at = active_borrowing.due_at

        delete book_borrowing_path(book, active_borrowing), **auth_headers

        active_borrowing.reload
        expect(active_borrowing.borrowed_at).to eq(original_borrowed_at)
        expect(active_borrowing.due_at).to eq(original_due_at)
      end
    end

    context "As a Librarian, I should not be able to return a book that is not borrowed" do
      let(:auth_headers) { { headers: devise_jwt_headers(librarian) } }

      it "returns 404 when no active borrowing exists" do
        # Return the book first
        active_borrowing.update!(returned_at: Time.current)

        delete book_borrowing_path(book, active_borrowing), **auth_headers

        expect(response).to have_http_status(:not_found)
        json_response = JSON.parse(response.body)
        expect(json_response['error']).to match(/no active borrowing/i)
      end
    end

    context "As a Member, I should not be able to mark a book as returned" do
      let(:auth_headers) { { headers: devise_jwt_headers(member) } }

      it "denies access when trying to return a book" do
        delete book_borrowing_path(book, active_borrowing), **auth_headers

        expect(response).to have_http_status(:forbidden)

        active_borrowing.reload
        expect(active_borrowing.returned_at).to be_nil
      end
    end

    context "As an unauthenticated user, I should not be able to return a book" do
      it "denies access when not authenticated" do
        delete book_borrowing_path(book, active_borrowing), as: :json

        expect(response).to have_http_status(:unauthorized)
      end
    end

    context "When the book does not exist" do
      let(:auth_headers) { { headers: devise_jwt_headers(librarian) } }

      it "returns 404 not found" do
        delete book_borrowing_path(book_id: 99999, id: active_borrowing.id), **auth_headers

        expect(response).to have_http_status(:not_found)
      end
    end

    context "When the borrowing does not exist" do
      let(:auth_headers) { { headers: devise_jwt_headers(librarian) } }

      it "returns 404 not found" do
        delete book_borrowing_path(book, id: 99999), **auth_headers

        expect(response).to have_http_status(:not_found)
      end
    end
  end

  describe "Other RESTful actions should not be available" do
    let(:auth_headers) { { headers: devise_jwt_headers(member) } }

    it "does not support GET /books/:book_id/borrowings (INDEX)", openapi: false do
      get book_borrowings_path(book), **auth_headers, as: :json

      expect(response).to have_http_status(:not_found)
    end

    it "does not support GET /books/:book_id/borrowings/:id (SHOW)", openapi: false do
      borrowing = Borrowing.create!(
        user: member,
        book: book,
        borrowed_at: Time.current,
        due_at: 2.weeks.from_now
      )

      get book_borrowing_path(book, borrowing), **auth_headers

      expect(response).to have_http_status(:not_found)
    end

    it "does not support PATCH/PUT /books/:book_id/borrowings/:id (UPDATE)", openapi: false do
      borrowing = Borrowing.create!(
        user: member,
        book: book,
        borrowed_at: Time.current,
        due_at: 2.weeks.from_now
      )

      patch book_borrowing_path(book, borrowing), **auth_headers, as: :json

      expect(response).to have_http_status(:not_found)
    end
  end
end
