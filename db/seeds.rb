demo = User.find_or_create_by!(email: "demo@promptdeck.dev") do |u|
  u.name = "Demo User"
  u.password = "password123"
  u.password_confirmation = "password123"
end

if Prompt.count.zero?
  Prompt.create!(
    author: demo,
    title: "Concise PR review",
    body: "Review this diff. Identify only the top 3 issues by impact. " \
          "For each, give a one-line summary and a fix suggestion. " \
          "Skip nits.",
    tags: "code-review,pr"
  )

  Prompt.create!(
    author: demo,
    title: "Summarise a long meeting transcript",
    body: "You will receive a meeting transcript. Produce: " \
          "1) a 5-bullet TL;DR, " \
          "2) decisions made, " \
          "3) action items with owners, " \
          "4) open questions.",
    tags: "summarise,meetings"
  )

  Prompt.create!(
    author: demo,
    title: "Bug triage",
    body: "Given this stack trace and recent diff, propose the 3 most " \
          "likely root causes ranked by probability, and the next " \
          "diagnostic step for each.",
    tags: "debugging"
  )
end

puts "Seeded #{User.count} users, #{Prompt.count} prompts."
