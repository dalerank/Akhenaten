module crt_sort

let SELECTION_SORT_SIZE = 8

function swap_items(var items : array<int>; a, b : int) {
    let item = items[a]
    items[a] = items[b]
    items[b] = item
}

function selection_sort(var items : array<int>; first, last : int; compare : block<(a, b : int) : int>) {
    var end = last
    while (end > first) {
        var largest = first
        for (i in range(first + 1, end + 1)) {
            if (invoke(compare, items[i], items[largest]) > 0) {
                largest = i
            }
        }
        swap_items(items, largest, end)
        end--
    }
}

function crt_sort(var items : array<int>; first, last : int; compare : block<(a, b : int) : int>) {
    let size = last - first + 1
    if (size <= SELECTION_SORT_SIZE) {
        selection_sort(items, first, last, compare)
        return
    }

    swap_items(items, first, first + size / 2)
    var low = first
    var high = last + 1
    while (true) {
        low++
        while (low <= last && invoke(compare, items[low], items[first]) <= 0) {
            low++
        }
        high--
        while (high > first && invoke(compare, items[high], items[first]) >= 0) {
            high--
        }
        if (high < low) {
            break
        }
        swap_items(items, low, high)
    }
    swap_items(items, first, high)
    crt_sort(items, first, high - 1, compare)
    crt_sort(items, low, last, compare)
}
