.pragma library
var version = "" /* VERSION */;
var scenes = [] /* ENTRIES */;

function indexFor(id, previousIndex) {
    if (id) return Math.max(0, scenes.findIndex(entry => entry.id === id))
    // Plasma 0.1 stored a position in a fixed three-scene list.
    const oldId = ["eagleflag", "beach", "deep_space"][previousIndex]
    return Math.max(0, scenes.findIndex(entry => entry.id === oldId))
}
