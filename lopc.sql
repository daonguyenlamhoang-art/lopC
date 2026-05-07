create database QLThuVien;
use QLThuVien;

create table Category (
	CategoryID varchar(5) primary key,
    CategoryName varchar(50)
);

create table Book (
	BookID varchar(6) primary key,
    Title varchar(100),
    Author varchar(50),
    PublishYear int,
    CategoryID varchar(5),

    foreign key (CategoryID)
    references Category(CategoryID)
);

create table Reader (
	ReaderID varchar(6) primary key,
    FullName varchar(50),
    Gender varchar(10),
    Phone varchar(15)
);

create table Borrow (
	ReaderID varchar(6),
    BookID varchar(6),
    BorrowDate date,
    ReturnDate date,
    FineAmount decimal(8,2),

    primary key (ReaderID, BookID),

    foreign key (ReaderID)
    references Reader(ReaderID),

    foreign key (BookID)
    references Book(BookID)
);

insert into Category
values
('C0001','Science'),
('C0002','Novel'),
('C0003','History');

insert into Book
values
('B001','Physics','John',2020,'C0001'),
('B002','Chemistry','David',2021,'C0001'),
('B003','Love Story','Anna',2019,'C0002'),
('B004','History Book','Tom',2018,'C0003');

insert into Reader
values
('R001','Nguyen Van A','Male','0901111111'),
('R002','Tran Thi B','Female','0902222222');

insert into Borrow
values
('R001','B001','2026-05-01','2026-05-10',100000),
('R002','B001','2026-05-02','2026-05-11',150000),
('R001','B002','2026-05-03','2026-05-12',200000);

-- câu 1
create view ViewBookBasic as
select
	Book.BookID,
    Book.Title,
    Category.CategoryName
from Book
join Category
on Book.CategoryID = Category.CategoryID;

select * from ViewBookBasic;

-- câu 2
create index idxTitle
on Book(Title);

-- câu 3
delimiter //

create procedure GetScienceBooks()
begin

	select
		Book.BookID,
        Book.Title,
        Category.CategoryName
	from Book
    join Category
    on Book.CategoryID = Category.CategoryID
    where Category.CategoryName = 'Science';

end //

delimiter ;

call GetScienceBooks();

-- câu 4a
create view ViewBookCountByCategory as
select
	Category.CategoryName,
    count(Book.BookID) as TotalBooks
from Category
join Book
on Category.CategoryID = Book.CategoryID
group by Category.CategoryName;

select * from ViewBookCountByCategory;

-- câu 4b
select *
from ViewBookCountByCategory
order by TotalBooks desc
limit 1;

-- câu 5a
delimiter //

create procedure GetMostBorrowedBook(
	in varCategoryID varchar(5)
)
begin

	select
		Book.BookID,
        Book.Title,
        count(Borrow.BookID) as TotalBorrow
	from Book
    join Borrow
    on Book.BookID = Borrow.BookID
    where Book.CategoryID = varCategoryID
    group by Book.BookID, Book.Title
    order by TotalBorrow desc
    limit 1;

end //

delimiter ;

-- câu 5b
call GetMostBorrowedBook('C0001');

-- câu 6a
create view ViewScienceBorrow as
select
	Borrow.ReaderID,
    Borrow.BookID,
    Borrow.FineAmount
from Borrow
join Book
on Borrow.BookID = Book.BookID
join Category
on Book.CategoryID = Category.CategoryID
where Category.CategoryName = 'Science';

select * from ViewScienceBorrow;

-- câu 6b
delimiter //

create procedure UpdateFineScience(
	in varReaderID varchar(6),
    in varBookID varchar(6),
    in varFine decimal(8,2)
)
begin

	if varFine > 500000 then
		set varFine = 500000;
	end if;

	update Borrow
    set FineAmount = varFine
    where ReaderID = varReaderID
    and BookID = varBookID;

end //

delimiter ;

-- câu 6c
call UpdateFineScience(
	'R001',
    'B001',
    700000
);

select * from ViewScienceBorrow;