require 'rails_helper'

RSpec.describe "Dashboards", type: :request do
  let!(:librarian) { User.create!(email: 'librarian@example.com', password: 'password123', user_type: 'Librarian') }
  let!(:member1) { User.create!(email: 'member1@example.com', password: 'password123', user_type: 'Member') }
  let!(:member2) { User.create!(email: 'member2@example.com', password: 'password123', user_type: 'Member') }

  let!(:book1) { Book.create!(title: 'The Great Gatsby', author: 'F. Scott Fitzgerald', genre: 'Fiction', isbn: '978-1', total_copies: 5) }
  let!(:book2) { Book.create!(title: '1984', author: 'George Orwell', genre: 'Dystopian', isbn: '978-2', total_copies: 3) }
  let!(:book3) { Book.create!(title: 'To Kill a Mockingbird', author: 'Harper Lee', genre: 'Fiction', isbn: '978-3', total_copies: 2) }

  describe "GET /dashboard" do
    context "As a Librarian, I want to see a dashboard with library statistics" do
      before do
        # Create various borrowings with different states
        # Active borrowing for member1 (not overdue)
        @active_borrowing = Borrowing.create!(
          user: member1,
          book: book1,
          borrowed_at: 5.days.ago,
          due_at: 9.days.from_now,
          returned_at: nil
        )

        # Overdue borrowing for member1
        @overdue_borrowing1 = Borrowing.create!(
          user: member1,
          book: book2,
          borrowed_at: 20.days.ago,
          due_at: 5.days.ago,
          returned_at: nil
        )

        # Overdue borrowing for member2
        @overdue_borrowing2 = Borrowing.create!(
          user: member2,
          book: book3,
          borrowed_at: 30.days.ago,
          due_at: 10.days.ago,
          returned_at: nil
        )

        # Borrowing due today
        @due_today_borrowing = Borrowing.create!(
          user: member2,
          book: book1,
          borrowed_at: 14.days.ago,
          due_at: Date.today.middle_of_day,
          returned_at: nil
        )

        # Returned borrowing (should not count as borrowed)
        @returned_borrowing = Borrowing.create!(
          user: member1,
          book: book1,
          borrowed_at: 30.days.ago,
          due_at: 16.days.ago,
          returned_at: 6.days.ago
        )
      end

      let(:auth_headers) { { headers: devise_jwt_headers(librarian) } }

      it "returns total books count" do
        get dashboard_path, **auth_headers

        expect(response).to have_http_status(:ok)

        json_response = JSON.parse(response.body)
        expect(json_response['total_books']).to eq(3)
      end

      it "returns total borrowed books count (active borrowings only)" do
        get dashboard_path, **auth_headers

        expect(response).to have_http_status(:ok)

        json_response = JSON.parse(response.body)
        expect(json_response['total_borrowed_books']).to eq(4)
      end

      it "returns books due today count" do
        get dashboard_path, **auth_headers

        expect(response).to have_http_status(:ok)

        json_response = JSON.parse(response.body)
        expect(json_response['books_due_today']).to have_attributes(size: 1).and all(
                                                                                   match(
                                                                                     hash_including(
                                                                                       'book' => be_present,
                                                                                       'user' => be_present
                                                                                     )
                                                                                   )
                                                                                 )
      end

      it "returns list of members with overdue books" do
        get dashboard_path, **auth_headers

        expect(response).to have_http_status(:ok)

        json_response = JSON.parse(response.body)
        expect(json_response['members_with_overdue_books']).to be_present

        # Should have 2 members with overdue books
        members_with_overdue = json_response['members_with_overdue_books']
        expect(members_with_overdue.length).to eq(2)

        # Verify structure includes user and overdue borrowings
        member1_data = members_with_overdue.find { |m| m['user']['email'] == 'member1@example.com' }
        expect(member1_data).to be_present
        expect(member1_data['overdue_borrowings']).to be_present
        expect(member1_data['overdue_borrowings'].length).to eq(1)

        member2_data = members_with_overdue.find { |m| m['user']['email'] == 'member2@example.com' }
        expect(member2_data).to be_present
        expect(member2_data['overdue_borrowings']).to be_present
        expect(member2_data['overdue_borrowings'].length).to eq(1)
      end

      it "includes book details in overdue borrowings" do
        get dashboard_path, **auth_headers

        expect(response).to have_http_status(:ok)

        json_response = JSON.parse(response.body)
        members_with_overdue = json_response['members_with_overdue_books']

        member1_data = members_with_overdue.find { |m| m['user']['email'] == 'member1@example.com' }
        overdue_borrowing = member1_data['overdue_borrowings'].first

        expect(overdue_borrowing['book']).to be_present
        expect(overdue_borrowing['book']['title']).to eq('1984')
        expect(overdue_borrowing['due_at']).to be_present
      end

      it "includes days overdue information" do
        get dashboard_path, **auth_headers

        expect(response).to have_http_status(:ok)

        json_response = JSON.parse(response.body)
        members_with_overdue = json_response['members_with_overdue_books']

        member1_data = members_with_overdue.find { |m| m['user']['email'] == 'member1@example.com' }
        overdue_borrowing = member1_data['overdue_borrowings'].first

        expect(overdue_borrowing['days_overdue']).to be > 0
        expect(overdue_borrowing['days_overdue']).to be_a(Integer)
      end

      it "does not include returned borrowings in overdue list" do
        get dashboard_path, **auth_headers

        expect(response).to have_http_status(:ok)

        json_response = JSON.parse(response.body)

        # The returned borrowing should not affect counts
        expect(json_response['total_borrowed_books']).to eq(4)
        # Member1 should only have 1 overdue (not the returned one)
        members_with_overdue = json_response['members_with_overdue_books']
        member1_data = members_with_overdue.find { |m| m['user']['email'] == 'member1@example.com' }
        expect(member1_data['overdue_borrowings'].length).to eq(1)
      end

      it "returns complete dashboard data structure" do
        get dashboard_path, **auth_headers

        expect(response).to have_http_status(:ok)

        json_response = JSON.parse(response.body)
        expect(json_response).to have_key('total_books')
        expect(json_response).to have_key('total_borrowed_books')
        expect(json_response).to have_key('books_due_today')
        expect(json_response).to have_key('members_with_overdue_books')
      end
    end

    context "As a Member, I want to see my personal borrowing dashboard" do
      before do
        # Member1's borrowings
        @member1_active = Borrowing.create!(
          user: member1,
          book: book1,
          borrowed_at: 5.days.ago,
          due_at: 9.days.from_now,
          returned_at: nil
        )

        @member1_overdue = Borrowing.create!(
          user: member1,
          book: book2,
          borrowed_at: 20.days.ago,
          due_at: 5.days.ago,
          returned_at: nil
        )

        @member1_returned = Borrowing.create!(
          user: member1,
          book: book3,
          borrowed_at: 30.days.ago,
          due_at: 16.days.ago,
          returned_at: 3.days.ago
        )

        # Member2's borrowings (should not be visible to member1)
        @member2_borrowing = Borrowing.create!(
          user: member2,
          book: book1,
          borrowed_at: 10.days.ago,
          due_at: 4.days.from_now,
          returned_at: nil
        )
      end

      let(:auth_headers) { { headers: devise_jwt_headers(member1) } }

      it "returns list of their active borrowings" do
        get dashboard_path, **auth_headers

        expect(response).to have_http_status(:ok)

        json_response = JSON.parse(response.body)
        expect(json_response['active_borrowings']).to be_present

        active_borrowings = json_response['active_borrowings']
        expect(active_borrowings.length).to eq(2) # 1 active + 1 overdue (both not returned)

        # Verify it includes book details
        borrowing = active_borrowings.first
        expect(borrowing['book']).to be_present
        expect(borrowing['due_at']).to be_present
      end

      it "returns list of their returned borrowings" do
        get dashboard_path, **auth_headers

        expect(response).to have_http_status(:ok)

        json_response = JSON.parse(response.body)
        expect(json_response['returned_borrowings']).to be_present

        returned_borrowings = json_response['returned_borrowings']
        expect(returned_borrowings.length).to eq(1)

        returned = returned_borrowings.first
        expect(returned['returned_at']).to be_present
        expect(returned['book']['title']).to eq('To Kill a Mockingbird')
      end

      it "identifies and returns their overdue borrowings" do
        get dashboard_path, **auth_headers

        expect(response).to have_http_status(:ok)

        json_response = JSON.parse(response.body)
        expect(json_response['overdue_borrowings']).to be_present

        overdue_borrowings = json_response['overdue_borrowings']
        expect(overdue_borrowings.length).to eq(1)

        overdue = overdue_borrowings.first
        expect(overdue['book']['title']).to eq('1984')
        expect(overdue['days_overdue']).to be > 0
      end

      it "includes due dates for all borrowings" do
        get dashboard_path, **auth_headers

        expect(response).to have_http_status(:ok)

        json_response = JSON.parse(response.body)

        json_response['active_borrowings'].each do |borrowing|
          expect(borrowing['due_at']).to be_present
          expect(borrowing['borrowed_at']).to be_present
        end
      end

      it "does NOT show other members' borrowings" do
        get dashboard_path, **auth_headers

        expect(response).to have_http_status(:ok)

        json_response = JSON.parse(response.body)

        # Member1 should only see their own borrowings
        all_borrowings = json_response['active_borrowings'] + json_response['returned_borrowings']
        all_borrowings.each do |borrowing|
          expect(borrowing['user_id']).to eq(member1.id)
        end

        # Should not have member2's borrowing
        expect(all_borrowings.length).to eq(3) # member1's 3 borrowings only
      end

      it "returns complete member dashboard data structure" do
        get dashboard_path, **auth_headers

        expect(response).to have_http_status(:ok)

        json_response = JSON.parse(response.body)
        expect(json_response).to have_key('active_borrowings')
        expect(json_response).to have_key('returned_borrowings')
        expect(json_response).to have_key('overdue_borrowings')

        # Should NOT have librarian-specific keys
        expect(json_response).not_to have_key('total_books')
        expect(json_response).not_to have_key('members_with_overdue_books')
      end

      it "calculates days overdue correctly for overdue books" do
        get dashboard_path, **auth_headers

        expect(response).to have_http_status(:ok)

        json_response = JSON.parse(response.body)
        overdue = json_response['overdue_borrowings'].first

        expect(overdue['days_overdue']).to be_a(Integer)
        expect(overdue['days_overdue']).to be >= 5 # due 5 days ago
      end
    end

    context "As an unauthenticated user" do
      it "returns 401 Unauthorized when accessing dashboard" do
        get dashboard_path, as: :json

        expect(response).to have_http_status(:unauthorized)
      end

      it "does not return any dashboard data without authentication" do
        get dashboard_path, as: :json

        expect(response).to have_http_status(:unauthorized)

        # Should not leak any data
        json_response = JSON.parse(response.body) rescue nil
        if json_response
          expect(json_response).not_to have_key('total_books')
          expect(json_response).not_to have_key('active_borrowings')
        end
      end
    end

    context "Edge cases" do
      it "handles empty library (no books)" do
        Book.destroy_all

        get dashboard_path, headers: devise_jwt_headers(librarian)

        expect(response).to have_http_status(:ok)

        json_response = JSON.parse(response.body)
        expect(json_response['total_books']).to eq(0)
        expect(json_response['total_borrowed_books']).to eq(0)
      end

      it "handles no active borrowings" do
        Borrowing.destroy_all

        get dashboard_path, headers: devise_jwt_headers(librarian)

        expect(response).to have_http_status(:ok)

        json_response = JSON.parse(response.body)
        expect(json_response['total_borrowed_books']).to eq(0)
        expect(json_response['books_due_today'].size).to eq(0)
        expect(json_response['members_with_overdue_books']).to eq([])
      end

      it "handles member with no borrowings" do
        get dashboard_path, headers: devise_jwt_headers(member1)

        expect(response).to have_http_status(:ok)

        json_response = JSON.parse(response.body)
        expect(json_response['active_borrowings']).to eq([])
        expect(json_response['returned_borrowings']).to eq([])
        expect(json_response['overdue_borrowings']).to eq([])
      end
    end
  end
end
