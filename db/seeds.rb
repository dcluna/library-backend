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

book1 = Book.find_by(title: 'The Great Gatsby')
book2 = Book.find_by(title: '1984')
book3 = Book.find_by(title: 'Harry Potter and the Philosopher\'s Stone')

# Member1 borrows The Great Gatsby
borrowing1 = Borrowing.find_or_create_by!(
  user: member1,
  book: book1,
  returned_at: nil
) do |b|
  b.borrowed_at = 5.days.ago
  b.due_at = 9.days.from_now
end
puts "✓ #{member1.email} borrowed '#{book1.title}' (due in 9 days)"

# Member2 borrowed and returned 1984
borrowing2 = Borrowing.find_or_create_by!(
  user: member2,
  book: book2
) do |b|
  b.borrowed_at = 20.days.ago
  b.due_at = 6.days.ago
  b.returned_at = 3.days.ago
end
puts "✓ #{member2.email} borrowed and returned '#{book2.title}'"

# Member3 borrows Harry Potter
borrowing3 = Borrowing.find_or_create_by!(
  user: member3,
  book: book3,
  returned_at: nil
) do |b|
  b.borrowed_at = 2.days.ago
  b.due_at = 12.days.from_now
end
puts "✓ #{member3.email} borrowed '#{book3.title}' (due in 12 days)"

puts "\n✅ Seed data created successfully!"
puts "\n📚 Library Statistics:"
puts "   Users: #{User.count} (#{User.where(user_type: 'Librarian').count} Librarians, #{User.where(user_type: 'Member').count} Members)"
puts "   Books: #{Book.count} titles"
puts "   Total Copies: #{Book.sum(:total_copies)}"
puts "   Active Borrowings: #{Borrowing.where(returned_at: nil).count}"
puts "   Returned Borrowings: #{Borrowing.where.not(returned_at: nil).count}"
puts "\n🔑 Test Credentials:"
puts "   Librarian: librarian@library.com / password123"
puts "   Member: member@library.com / password123"
puts "   Additional Members: alice@library.com / password123, bob@library.com / password123"
