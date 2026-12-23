pragma ComponentBehavior: Bound
import QtQuick

LibraryCombo {
    id: filter

    required property var library
    property string selection: ""

    function matches(asset) {
        const tags = asset.tags || [];
        return !selection || (selection === "untagged" ? tags.length === 0 : tags.some(tag => "tag:"
                                                                                              + tag.toLocaleLowerCase(
                                                                                                  ) === selection.toLocaleLowerCase(
                                                                                                  )));
    }

    model: [
        {
            text: "All tags",
            value: ""
        },
        {
            text: "Untagged",
            value: "untagged"
        }
    ].concat(library.tags.map(tag => ({
        text: tag,
        value: "tag:" + tag
    })))
    textRole: "text"
    valueRole: "value"
    currentIndex: Math.max(0, model.findIndex(item => item.value === selection))
    Accessible.name: "Filter media by tag"

    onActivated: index => selection = model[index].value
    onModelChanged: {
        if (!model.some(item => item.value === selection))
            selection = "";
    }
}
