# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).

puts "🌱 Seeding database..."

# Create Users
puts "Creating users..."

librarian = User.find_or_create_by!(email: 'librarian@library.com') do |user|
  user.password = 'password123'
  user.password_confirmation = 'password123'
  user.user_type = 'Librarian'
end
puts "✓ Created Librarian: #{librarian.email} (password: password123)"

member1 = User.find_or_create_by!(email: 'member@library.com') do |user|
  user.password = 'password123'
  user.password_confirmation = 'password123'
  user.user_type = 'Member'
end
puts "✓ Created Member: #{member1.email} (password: password123)"

member2 = User.find_or_create_by!(email: 'alice@library.com') do |user|
  user.password = 'password123'
  user.password_confirmation = 'password123'
  user.user_type = 'Member'
end
puts "✓ Created Member: #{member2.email} (password: password123)"

member3 = User.find_or_create_by!(email: 'bob@library.com') do |user|
  user.password = 'password123'
  user.password_confirmation = 'password123'
  user.user_type = 'Member'
end
puts "✓ Created Member: #{member3.email} (password: password123)"

# Create Books
puts "\nCreating books..."

books_data = [
  {
    title: 'The Great Gatsby',
    author: 'F. Scott Fitzgerald',
    genre: 'Fiction',
    isbn: '978-0-7432-7356-5',
    total_copies: 3
  },
  {
    title: '1984',
    author: 'George Orwell',
    genre: 'Dystopian',
    isbn: '978-0-452-28423-4',
    total_copies: 2
  },
  {
    title: 'To Kill a Mockingbird',
    author: 'Harper Lee',
    genre: 'Fiction',
    isbn: '978-0-06-112008-4',
    total_copies: 4
  },
  {
    title: 'Pride and Prejudice',
    author: 'Jane Austen',
    genre: 'Romance',
    isbn: '978-0-14-143951-8',
    total_copies: 2
  },
  {
    title: 'The Catcher in the Rye',
    author: 'J.D. Salinger',
    genre: 'Fiction',
    isbn: '978-0-316-76948-0',
    total_copies: 3
  },
  {
    title: 'Harry Potter and the Philosopher\'s Stone',
    author: 'J.K. Rowling',
    genre: 'Fantasy',
    isbn: '978-0-7475-3269-9',
    total_copies: 5
  },
  {
    title: 'The Hobbit',
    author: 'J.R.R. Tolkien',
    genre: 'Fantasy',
    isbn: '978-0-547-92822-7',
    total_copies: 3
  },
  {
    title: 'Brave New World',
    author: 'Aldous Huxley',
    genre: 'Dystopian',
    isbn: '978-0-06-085052-4',
    total_copies: 2
  },
  {
    title: 'The Lord of the Rings',
    author: 'J.R.R. Tolkien',
    genre: 'Fantasy',
    isbn: '978-0-544-00341-5',
    total_copies: 4
  },
  {
    title: 'Animal Farm',
    author: 'George Orwell',
    genre: 'Dystopian',
    isbn: '978-0-452-28424-1',
    total_copies: 3
  },
  {
    title: 'The Chronicles of Narnia',
    author: 'C.S. Lewis',
    genre: 'Fantasy',
    isbn: '978-0-06-076489-7',
    total_copies: 2
  },
  {
    title: 'Jane Eyre',
    author: 'Charlotte Brontë',
    genre: 'Romance',
    isbn: '978-0-14-144114-6',
    total_copies: 2
  },
  {
    title: 'Moby-Dick',
    author: 'Herman Melville',
    genre: 'Adventure',
    isbn: '978-0-14-243724-7',
    total_copies: 2
  },
  {
    title: 'Wuthering Heights',
    author: 'Emily Brontë',
    genre: 'Romance',
    isbn: '978-0-14-143955-6',
    total_copies: 2
  },
  {
    title: 'The Picture of Dorian Gray',
    author: 'Oscar Wilde',
    genre: 'Fiction',
    isbn: '978-0-14-143957-0',
    total_copies: 2
  }
]

books_data.each do |book_data|
  book = Book.find_or_create_by!(isbn: book_data[:isbn]) do |b|
    b.title = book_data[:title]
    b.author = book_data[:author]
    b.genre = book_data[:genre]
    b.total_copies = book_data[:total_copies]
  end
  puts "✓ Created book: #{book.title} by #{book.author} (#{book.total_copies} copies)"
end

# Create some sample borrowings
puts "\nCreating sample borrowings..."

# Books due each day for the next week (Day 1-7)
borrowing_schedule = [
  {
    user: member1,
    book: Book.find_by(title: 'To Kill a Mockingbird'),
    borrowed_at: 15.days.ago,
    due_at: Date.yesterday,
    returned_at: nil,
    day: 0
  },
  {
    user: member1,
    book: Book.find_by(title: 'To Kill a Mockingbird'),
    borrowed_at: 13.days.ago,
    due_at: 1.day.from_now,
    returned_at: nil,
    day: 1
  },
  {
    user: member2,
    book: Book.find_by(title: 'Pride and Prejudice'),
    borrowed_at: 12.days.ago,
    due_at: 2.days.from_now,
    returned_at: nil,
    day: 2
  },
  {
    user: member3,
    book: Book.find_by(title: 'The Catcher in the Rye'),
    borrowed_at: 11.days.ago,
    due_at: 3.days.from_now,
    returned_at: nil,
    day: 3
  },
  {
    user: member1,
    book: Book.find_by(title: 'The Hobbit'),
    borrowed_at: 10.days.ago,
    due_at: 4.days.from_now,
    returned_at: nil,
    day: 4
  },
  {
    user: member2,
    book: Book.find_by(title: 'Brave New World'),
    borrowed_at: 9.days.ago,
    due_at: 5.days.from_now,
    returned_at: nil,
    day: 5
  },
  {
    user: member3,
    book: Book.find_by(title: 'Animal Farm'),
    borrowed_at: 8.days.ago,
    due_at: 6.days.from_now,
    returned_at: nil,
    day: 6
  },
  {
    user: member1,
    book: Book.find_by(title: 'Jane Eyre'),
    borrowed_at: 7.days.ago,
    due_at: 7.days.from_now,
    returned_at: nil,
    day: 7
  },
  # Books due after the next week (not due this week)
  {
    user: member2,
    book: Book.find_by(title: 'The Great Gatsby'),
    borrowed_at: 5.days.ago,
    due_at: 9.days.from_now,
    returned_at: nil,
    day: 9
  },
  {
    user: member3,
    book: Book.find_by(title: 'Harry Potter and the Philosopher\'s Stone'),
    borrowed_at: 2.days.ago,
    due_at: 12.days.from_now,
    returned_at: nil,
    day: 12
  },
  {
    user: member1,
    book: Book.find_by(title: 'The Lord of the Rings'),
    borrowed_at: 0.days.ago,
    due_at: 14.days.from_now,
    returned_at: nil,
    day: 14
  },
  # Returned books
  {
    user: member2,
    book: Book.find_by(title: '1984'),
    borrowed_at: 20.days.ago,
    due_at: 6.days.ago,
    returned_at: 3.days.ago,
    day: nil
  },
  {
    user: member3,
    book: Book.find_by(title: 'Moby-Dick'),
    borrowed_at: 25.days.ago,
    due_at: 11.days.ago,
    returned_at: 8.days.ago,
    day: nil
  }
]

borrowing_schedule.each do |schedule|
  borrowing = Borrowing.find_or_create_by!(
    user: schedule[:user],
    book: schedule[:book]
  ) do |b|
    b.borrowed_at = schedule[:borrowed_at]
    b.due_at = schedule[:due_at]
    b.returned_at = schedule[:returned_at]
  end

  if schedule[:returned_at]
    puts "✓ #{schedule[:user].email} borrowed and returned '#{schedule[:book].title}'"
  elsif schedule[:day] && schedule[:day] <= 7
    puts "✓ #{schedule[:user].email} borrowed '#{schedule[:book].title}' (due in #{schedule[:day]} day#{'s' unless schedule[:day] == 1})"
  else
    days = ((schedule[:due_at] - Time.current) / 1.day).round
    puts "✓ #{schedule[:user].email} borrowed '#{schedule[:book].title}' (due in #{days} days - not due this week)"
  end
end

puts "\n✅ Seed data created successfully!"
puts "\n📚 Library Statistics:"
puts "   Users: #{User.count} (#{User.where(user_type: 'Librarian').count} Librarians, #{User.where(user_type: 'Member').count} Members)"
puts "   Books: #{Book.count} titles"
puts "   Total Copies: #{Book.sum(:total_copies)}"
puts "   Active Borrowings: #{Borrowing.active.count}"
puts "   Returned Borrowings: #{Borrowing.returned.count}"
puts "   Overdue Borrowings: #{Borrowing.overdue.count}"
puts "\n🔑 Test Credentials:"
puts "   Librarian: librarian@library.com / password123"
puts "      Active Borrowings: #{Borrowing.where(user: librarian).active.count}"
puts "      Returned Borrowings: #{Borrowing.where(user: librarian).returned.count}"
puts "      Overdue Borrowings: #{Borrowing.where(user: librarian).overdue.count}"
puts "   Member: member@library.com / password123"
puts "      Active Borrowings: #{Borrowing.where(user: member1).active.count}"
puts "      Returned Borrowings: #{Borrowing.where(user: member1).returned.count}"
puts "      Overdue Borrowings: #{Borrowing.where(user: member1).overdue.count}"
puts "   Additional Members: alice@library.com / password123, bob@library.com / password123"
