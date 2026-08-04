# Demo login: demo@example.com / password
# Keep this production-safe (no Fabrication/Faker — those gems are development-only).

demo = User.find_or_initialize_by(email: "demo@example.com")
demo.assign_attributes(
  name: "Demo User",
  mobile_number: "9999999999",
  password: "password",
  password_confirmation: "password"
)
demo.save!

sample_friends = [
  ["Alex Rivera", "alex@example.com"],
  ["Jordan Lee", "jordan@example.com"],
  ["Sam Patel", "sam@example.com"],
  ["Casey Morgan", "casey@example.com"],
  ["Riley Chen", "riley@example.com"],
  ["Avery Brooks", "avery@example.com"],
  ["Quinn Harper", "quinn@example.com"],
  ["Jamie Ortiz", "jamie@example.com"],
  ["Taylor Kim", "taylor@example.com"],
  ["Morgan Blake", "morgan@example.com"]
]

sample_friends.each_with_index do |(name, email), index|
  user = User.find_or_initialize_by(email: email)
  next if user.persisted?

  user.assign_attributes(
    name: name,
    mobile_number: format("90000000%02d", index),
    password: "password",
    password_confirmation: "password"
  )
  user.save!
end
