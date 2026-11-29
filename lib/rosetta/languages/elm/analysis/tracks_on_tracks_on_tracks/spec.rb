# docs/analysis.md defines the helpers in this file.
# The exercise teaches lists, so each function asks for the function or
# operator that does its job.
module Rosetta::Languages::Elm::Analysis
  class TracksOnTracksOnTracks < Common
    guard_requires! "{{...}} :: {{...}}", "(::)", in: "addLanguage", comment: "elm.tracks-on-tracks-on-tracks.use_cons",
type: :essential
    guard_requires! "List.length", in: "countLanguages", comment: "elm.tracks-on-tracks-on-tracks.use_length", type: :essential
    guard_requires! "List.reverse", in: "reverseList", comment: "elm.tracks-on-tracks-on-tracks.use_reverse", type: :essential
    guard_requires! :case_of_expr, in: "excitingList", comment: "elm.tracks-on-tracks-on-tracks.use_case", type: :essential
  end
end
