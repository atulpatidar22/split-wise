# This file should contain all the record creation needed to seed the database with its default values.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Demo login: demo@example.com / password

demo = User.find_or_initialize_by(email: "demo@example.com")
demo.assign_attributes(
  name: "Demo User",
  mobile_number: "9999999999",
  password: "password",
  password_confirmation: "password"
)
demo.save!

Fabricate.times(10, :user) if User.where.not(email: "demo@example.com").count < 10
