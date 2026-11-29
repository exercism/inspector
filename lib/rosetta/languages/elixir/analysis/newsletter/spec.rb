# docs/analysis.md defines the helpers in this file.
# The exercise teaches files and IO. The functions that write or close a
# file already return `:ok`, so they don't need to end with it.
module Rosetta::Languages::Elixir::Analysis
  class Newsletter < Common
    guard_avoids_ending_with! ":ok", in: "close_log", comment: "elixir.newsletter.close_log_returns_implicitly"
    guard_avoids! "IO.write", in: "log_sent_email", comment: "elixir.newsletter.log_sent_email_prefer_io_puts"
    guard_avoids_ending_with! ":ok", in: "log_sent_email", comment: "elixir.newsletter.log_sent_email_returns_implicitly"
    guard_avoids_ending_with! ":ok", in: "send_newsletter", comment: "elixir.newsletter.send_newsletter_returns_implicitly"
    guard_calls! "open_log", "close_log", "read_emails", "log_sent_email", in: "send_newsletter",
      comment: "elixir.newsletter.send_newsletter_reuses_functions"

    # The tests write to the file, so it must be opened with `:write`,
    # alongside any other options.
    guard_requires!(*%w[File.open File.open! open open!].map { |open| "#{open}({{_}}, [{{...}}, :write, {{...}}])" },
                    in: "open_log", comment: "elixir.newsletter.open_log_uses_option_write", type: :essential)
    guard_common_checks!
  end
end
