require_relative "stage_helper"

class ElmTicketPleaseAnalysisTest < Minitest::Test
  include ElmAnalysis

  def slug = "ticket-please"

  def test_empty_comment_without_a_tuple_and_ignore
    assert_equal ["elm.ticket-please.destructure_emptyComment_argument"],
analyse("emptyComment pair =\n    String.isEmpty (Tuple.second pair)")
    assert_empty analyse("emptyComment ( _, comment ) =\n    String.isEmpty comment")
  end

  def test_number_of_creator_comments_arguments
    assert_equal ["elm.ticket-please.destructure_numberOfCreatorComments_argument"],
      analyse("numberOfCreatorComments ticket =\n    let\n        ( a, b ) = x\n    in\n    List.map (\\( c, d ) -> c) a")
  end

  def test_number_of_creator_comments_expressions
    key = "elm.ticket-please.destructure_numberOfCreatorComments_expressions"
    assert_equal [key], analyse("numberOfCreatorComments (Ticket { createdBy, comments }) =\n    List.length comments")
    assert_equal [key],
      analyse("numberOfCreatorComments (Ticket { createdBy, comments }) =\n    let\n        ( a, b ) = createdBy\n    in\n" \
              "    List.length comments")
    assert_empty analyse("numberOfCreatorComments (Ticket { createdBy, comments }) =\n    let\n        ( a, b ) = createdBy\n" \
                         "    in\n" \
                         "    List.filter (\\( c, d ) -> c == a) comments |> List.length")
  end

  def test_assigned_to_dev_team
    assert_equal ["elm.ticket-please.destructure_assignedToDevTeam_argument"], analyse("assignedToDevTeam ticket =\n    True")
    assert_equal ["elm.ticket-please.destructure_assignedToDevTeam_expressions"],
      analyse("assignedToDevTeam (Ticket { assignedTo }) =\n    case assignedTo of\n        Just _ -> True\n        Nothing -> False")
    assert_empty analyse("assignedToDevTeam (Ticket { assignedTo }) =\n    case assignedTo of\n" \
                         "        Just (User \"Alice\") -> True\n        _ -> False")
  end

  def test_assign_ticket_to
    assert_equal ["elm.ticket-please.assignTicketTo_use_record_update", "elm.ticket-please.destructure_assignTicketTo_argument"],
      analyse("assignTicketTo user ticket =\n    ticket")
    assert_equal ["elm.ticket-please.assignTicketTo_ignore_cases"],
      analyse("assignTicketTo user (Ticket ({ status } as t)) =\n    case status of\n        Closed -> Ticket t\n" \
              "        Open -> Ticket { t | assignedTo = Just user }")
    assert_empty analyse("assignTicketTo user (Ticket ({ status } as t)) =\n    case status of\n        Closed -> Ticket t\n" \
                         "        _ -> Ticket { t | assignedTo = Just user }")
  end
end
