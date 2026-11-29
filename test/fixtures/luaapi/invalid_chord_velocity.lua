local resound = require("resound")

local note = n(c4, {1})
note.velocity = 1.1

resound.addInstrument({name = "synth", plugin = "Vital"}).pushChords("synth", {note}, {at = 1})
