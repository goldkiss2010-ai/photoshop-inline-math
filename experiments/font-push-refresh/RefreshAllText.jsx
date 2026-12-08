#target photoshop
// Tested on a disposable PSD. Mixed character formatting is not yet verified.
if (app.documents.length !== 1) {
    alert("Open only the test PSD.");
} else {
    var updated = 0;
    var failed = [];
    var doc = app.activeDocument;
    var originalLayer = doc.activeLayer;

    function refreshLayers(container) {
        for (var i = 0; i < container.layers.length; i++) {
            var layer = container.layers[i];
            if (layer.typename === "LayerSet") {
                refreshLayers(layer);
                continue;
            }
            if (layer.kind !== LayerKind.TEXT) continue;
            try {
                doc.activeLayer = layer;
                var content = layer.textItem.contents;
                layer.textItem.contents = content;
                app.refresh();
                updated++;
            } catch (e) {
                failed.push(layer.name + ": " + e.message);
            }
        }
    }
    function runRefresh() {
        try {
            refreshLayers(doc);
        } finally {
            doc.activeLayer = originalLayer;
            app.refresh();
        }
    }
    doc.suspendHistory("Refresh All Text Layers", "runRefresh()");
    alert("Processed: " + updated + "\nFailed: " + failed.length +
          "\n" + failed.join("\n"));
}
