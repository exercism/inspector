require_relative "stage_helper"

class ElixirNewsletterAnalysisTest < Minitest::Test
  include ElixirAnalysis

  GOOD = <<~ELIXIR.freeze
    def read_emails(path), do: path |> File.read!() |> String.split()
    def open_log(path), do: File.open!(path, [:write])
    def log_sent_email(pid, email), do: IO.puts(pid, email)
    def close_log(pid), do: File.close(pid)
    def send_newsletter(emails_path, log_path, send_fun) do
      log = open_log(log_path)
      for email <- read_emails(emails_path), send_fun.(email) == :ok, do: log_sent_email(log, email)
      close_log(log)
    end
  ELIXIR

  def test_the_expected_solution_gets_no_comment
    assert_empty analyse(GOOD)
  end

  def test_ending_with_ok
    assert_equal ["elixir.newsletter.close_log_returns_implicitly"],
      analyse(GOOD.sub("def close_log(pid), do: File.close(pid)", "def close_log(pid) do\n  File.close(pid)\n  :ok\nend"))
    assert_equal ["elixir.newsletter.send_newsletter_returns_implicitly"],
      analyse(GOOD.sub("  close_log(log)\n", "  close_log(log)\n  :ok\n"))
  end

  def test_io_write
    assert_equal ["elixir.newsletter.log_sent_email_prefer_io_puts"],
      analyse(GOOD.sub("IO.puts(pid, email)", "IO.write(pid, email <> \"\\n\")"))
  end

  def test_log_sent_email_ending_with_ok
    assert_equal ["elixir.newsletter.log_sent_email_returns_implicitly"],
      analyse(GOOD.sub("def log_sent_email(pid, email), do: IO.puts(pid, email)",
                       "def log_sent_email(pid, email) do\n  IO.puts(pid, email)\n  :ok\nend"))
  end

  def test_no_reuse
    assert_equal ["elixir.newsletter.send_newsletter_reuses_functions"], analyse(GOOD.sub("  close_log(log)\n", "  File.close(log)\n"))
  end

  def test_opening_without_write
    assert_equal ["elixir.newsletter.open_log_uses_option_write"], analyse(GOOD.sub("[:write]", "[:append]"))
    assert_empty analyse(GOOD.sub("[:write]", "[:write, :utf8]"))
  end

  private
  def analyse(body) = comments("newsletter", "defmodule Newsletter do\n#{body.gsub(/^(?=.)/, '  ')}\nend\n")
end
