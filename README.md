# AgriChem website (PHP + MySQL)

Two pages on one database:
- `shop.php`  customer shop. Orders are saved to Customers, Orders and Order Details, and stock goes down.
- `admin.php` staff dashboard (sign in with the admin login in config.php). Staff can mark orders Pending, Delivered or Cancelled.

## Run it locally
1. Install XAMPP (or any PHP 8+ and MySQL/MariaDB setup) and start Apache and MySQL.
2. Copy this folder into `htdocs/agrichem/`.
3. In phpMyAdmin, open the Import tab and import `database.sql`. It creates the `agrichem` database with your tables and data.
4. Copy `config.sample.php` to `config.php`, then put in your MySQL user and password and set a new `admin_pass`. `config.php` is listed in `.gitignore` so it never goes to GitHub.
5. Open http://localhost/agrichem/shop.php and http://localhost/agrichem/admin.php

If the admin login keeps asking for a password on some hosts (PHP running as FastCGI), ask your host to pass the Authorization header through.

## Notes
- Table and column names are exactly as in your database. `database.sql` only swaps the double quotes for MySQL backticks.
- Web orders get a customer matched by phone number (or a new Individual customer) and no employee until staff assign one in the database.
- `logo.svg` is a recreation of the AgriChem Africa Ltd logo in its green, yellow and red. To use the original artwork, save it as `logo.png` and change `logo.svg` to `logo.png` in `shop.php` and `admin.php`.
