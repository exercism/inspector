# docs/analysis.md defines the helpers in this file.
# The exercise teaches record update syntax and extensible records.
module Rosetta::Languages::Elm::Analysis
  class Bandwagoner < Common
    guard_requires! "{ {{_}} | {{...}} = {{...}} }", in: "replaceCoach", comment: "elm.bandwagoner.use_record_update_syntax"

    def call
      check_for_extensible_record_signature!
    end

    private
    ### Checks ###

    # Ask for a signature with an extensible record, such as
    # `rootForTeam : { a | team : Team } -> Bool`, as the instructions do.
    def check_for_extensible_record_signature!
      return unless declaration_named("rootForTeam")

      essential!("elm.bandwagoner.use_extensible_record_signature") unless extensible_record?(signature_of("rootForTeam"))
    end

    ### Questions ###

    def extensible_record?(signature)
      found = false
      signature&.each_descendant { |node| found ||= node.type == "record_type" && !node[:baseRecord].nil? }
      found
    end
  end
end
