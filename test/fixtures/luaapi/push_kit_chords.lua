local resound = require("resound")
    .addSample({name = "kick", path = "kick.wav"})
    .addSample({name = "hat", path = "hat.wav"})

resound.pushKitChords({
    k({"kick"}, {0.5}),
    k({"hat"}, {0.25}),
    k({"kick", "hat"}, {0.25}),
}, {at = 2, times = 3})
