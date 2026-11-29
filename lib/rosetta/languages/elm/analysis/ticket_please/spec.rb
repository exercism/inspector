# docs/analysis.md defines the helpers in this file.
# The exercise teaches destructuring, so each function asks for the kinds
# of pattern that its instructions name.
module Rosetta::Languages::Elm::Analysis
  class TicketPlease < Common
    guard_requires! "{ {{_}} | {{...}} = {{...}} }", in: "assignTicketTo",
comment: "elm.ticket-please.assignTicketTo_use_record_update"

    # The comment for each function and place, and the kinds of pattern
    # that it asks for. Each comment is essential.
    #   emptyComment ( _, comment )
    #   numberOfCreatorComments (Ticket { createdBy, comments })
    DESTRUCTURING = [
      ["destructure_emptyComment_argument", "emptyComment", :arguments, [:tuple, :ignore]],
      ["destructure_numberOfCreatorComments_argument", "numberOfCreatorComments", :arguments, [:named, :record]],
      ["destructure_numberOfCreatorComments_expressions", "numberOfCreatorComments", :let, [:tuple]],
      ["destructure_numberOfCreatorComments_expressions", "numberOfCreatorComments", :lambda, [:tuple]],
      ["destructure_assignedToDevTeam_argument", "assignedToDevTeam", :arguments, [:named, :record]],
      ["destructure_assignedToDevTeam_expressions", "assignedToDevTeam", :case, [:named, :string]],
      ["destructure_assignTicketTo_argument", "assignTicketTo", :arguments, [:named, :record, :as]]
    ].freeze

    def call
      check_destructuring!
      check_for_ignored_cases!
    end

    private
    ### Checks ###

    def check_destructuring!
      DESTRUCTURING.each do |key, name, place, kinds|
        function = function_named(name)
        next unless function

        essential!("elm.ticket-please.#{key}") unless kinds.all? { |kind| destructures?(function, place, kind) }
      end
    end

    # Ask for a `_` branch in assignTicketTo's `case`.
    def check_for_ignored_cases!
      function = function_named("assignTicketTo")
      return unless function

      actionable!("elm.ticket-please.assignTicketTo_ignore_cases") unless destructures?(function, :case, :ignore)
    end
  end
end
