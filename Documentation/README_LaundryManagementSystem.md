# Laundry Management System

## Project Overview

Laundry Management System is a Laravel-based web application designed to manage the daily operations of a laundry business in an organized and reliable way. The system helps the laundry staff and administrator manage customers, laundry orders, items, services, pricing, invoices, payments, and delivery status through a centralized web interface.

The system focuses on reducing manual paperwork, improving pricing accuracy, organizing customer records, and simplifying the process of creating orders and invoices.

## Main Features

- User authentication using phone number and password.
- Role-based access for Admin, Employee, and Customer users.
- Customer management: add, view, edit, and manage customer records.
- Catalog management for laundry items and services.
- Pricing management based on item and service combinations.
- Laundry order creation through an order wizard.
- Add order details such as items, services, quantities, urgency level, delivery option, and notes.
- Automatic price calculation based on service, item, quantity, urgent fees, and delivery fees.
- Automatic invoice generation after order creation.
- Support for normal and urgent invoices within the same order when needed.
- Invoice viewing and printing.
- Payment management with full and partial payment support.
- Automatic update of invoice status: unpaid, partial, or paid.
- Delivery status management and tracking.
- System settings management for delivery fees, urgency percentage, and pickup timing.

## Technologies Used

- Laravel 10: Backend framework and MVC application structure.
- PHP 8.1 or later: Backend runtime.
- MySQL: Relational database management system.
- XAMPP Control Panel: Local development environment using Apache and MySQL.
- Blade Templates: Server-side view rendering.
- HTML5 / CSS3 / JavaScript: Frontend structure, styling, and interaction.
- Vite: Frontend asset bundling during development.
- Composer: PHP dependency manager.
- npm: Frontend dependency manager.
- Visual Studio Code: Source code editor.

## Project Structure

```text
app/                Laravel application logic, models, controllers, middleware
bootstrap/          Laravel bootstrap files
config/             Configuration files
database/           Migrations, seeders, and database schema
public/             Public assets and entry point
resources/views/    Blade user interface files
routes/             Web and API route definitions
storage/            Logs, cache, and generated files
tests/              Application tests
.env.example        Environment configuration example
artisan             Laravel command-line tool
composer.json       PHP dependencies
package.json        Frontend dependencies
```

## Database Overview

The system uses a MySQL database named:

```text
laundry_system
```

Main database tables include:

- users: Stores admin, employee, and customer accounts.
- catalog: Stores laundry items and services using `catalog_type`.
- pricing: Stores pricing rules between items and services.
- orders: Stores main laundry order records.
- order_details: Stores order items, services, quantity, urgency, delivery, and line totals.
- invoices: Stores generated invoices and payment status.
- payments: Stores payment records for invoices.
- delivery_statuses: Stores order delivery status updates.
- settings: Stores configurable system values such as delivery fee and urgency percentage.

## Installation & Setup

### Requirements

- PHP 8.1 or later
- Composer
- Node.js and npm
- XAMPP Control Panel
- MySQL
- Visual Studio Code or any code editor
- Modern browser such as Chrome, Firefox, Edge, or Safari

### Steps

#### 1. Download the Project

Download the project file from the provided link and extract it to your computer.
Or extracted folder contains projects files :
\LaundryManagementSystem_Project\Al-Andalus_Laundry\LaundryManagementSystem.rar
Make sure the extracted folder contains Laravel files such as:

```text
app
database
resources
routes
composer.json
artisan
```

#### 2. Open the Project

Open the extracted project folder using Visual Studio Code.

Then open the integrated terminal inside VS Code.

#### 3. Start XAMPP Services

Open XAMPP Control Panel and start:

```text
Apache
MySQL
```

Then open phpMyAdmin:

```text
http://localhost/phpmyadmin
```

#### 4. Create the Database

Create a new MySQL database named:

```text
laundry_system
```

Make sure the database name matches the database name in the `.env` file.

#### 5. Configure the Environment File

If the project does not contain a `.env` file, copy `.env.example` and rename it to:

```text
.env
```

Update the database configuration as follows:

```env
DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=laundry_system
DB_USERNAME=root
DB_PASSWORD=
```

In XAMPP, the default MySQL username is usually `root`, and the password is usually empty.

#### 6. Install Backend Dependencies

Run:

```bash
composer install
```

#### 7. Generate Application Key

Run:

```bash
php artisan key:generate
```

#### 8. Run Database Migrations and Seeders

Run:

```bash
php artisan migrate --seed
```

This command creates the database tables and inserts initial data such as users, catalog items, services, pricing, and settings.

If you want to rebuild the database from zero, run:

```bash
php artisan migrate:fresh --seed
```

#### 9. Install Frontend Dependencies

Run:

```bash
npm install
```

#### 10. Run the Project Locally

Open two terminals inside VS Code.

In the first terminal, start Laravel:

```bash
php artisan serve
```

A local link will appear, usually:

```text
http://127.0.0.1:8000
```

In the second terminal, start Vite:

```bash
npm run dev
```

#### 11. Access the Website

Open the following link in your browser:

```text
http://127.0.0.1:8000
```

The system will run locally using Laravel with XAMPP MySQL.

## Default Login Accounts

If the seeders are executed successfully, the following test accounts can be used:

### Admin

```text
Phone: 7777777788
Password: admin123
```

### Employee

```text
Phone: 0555555555
Password: employee123
```

### Customer

```text
Phone: 0500000001
Password: customer123
```

## Test Cases Summary

- Login works correctly for Admin, Employee, and Customer.
- Invalid login credentials are rejected.
- Admin can manage users, catalog, pricing, and settings.
- Employee can create customers and laundry orders.
- Customer or employee can create a laundry order through the order wizard.
- The system calculates pricing based on item, service, quantity, urgency, and delivery.
- The system creates normal and/or urgent invoices correctly.
- Invoice status changes correctly after partial or full payment.
- The system prevents payment amounts greater than the remaining invoice amount.
- Delivery status can be added and updated for orders.
- Invoice printing displays the correct customer, order, and payment details.

## Deliverables

- Laravel source code.
- MySQL database migrations and seeders.
- Blade user interface files.
- SRS documentation.
- UML diagrams.
- Final project report.
- Project RAR package.

## Assumptions & Limitations

- The system is intended to run locally using XAMPP during development.
- The database used is MySQL.
- Customers are stored in the `users` table using the `customer` role.
- Items and services are stored in the `catalog` table using `catalog_type`.
- The project does not include a real online payment gateway.
- The project does not include advanced reports as a fully implemented feature.
- The project does not include real-time delivery tracking on a map.
- The project manages laundry order data but does not control the physical washing process.

## Future Enhancements

- Add advanced financial and operational reports.
- Add WhatsApp or SMS notifications for order status updates.
- Add QR code tracking for invoices and order status.
- Add a customer mobile application.
- Improve delivery management with driver and delivery-time tracking.
- Add automated backup for the MySQL database.
- Add automated unit and feature tests.
- Refactor business logic into dedicated service classes.

## References

- Laravel Documentation: https://laravel.com/docs
- PHP Documentation: https://www.php.net/docs.php
- MySQL Documentation: https://dev.mysql.com/doc/
- Composer Documentation: https://getcomposer.org/doc/
- Vite Documentation: https://vitejs.dev/guide/
- XAMPP Documentation: https://www.apachefriends.org/docs/
