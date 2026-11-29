local resound = require("resound")

local quiet = n(c4, {1})
quiet.velocity = 0.25

local loud = n(c4, {1})
loud.velocity = 1

resound.addInstrument({name = "synth", plugin = "Vital"}).pushChords("synth", {quiet, loud}, {at = 1})
