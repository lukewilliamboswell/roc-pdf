## A stable merge sort. The compiler makes one copy of a sort for each item type
## and comparison, and a copy of this one is much smaller than a copy of the
## builtin `sort_with`. Sorted input returns without an allocation.
KernelSort :: [].{
	sort_with : List(a), (a, a -> [Before, Same, After]) -> List(a)
	sort_with = |items, compare| {
		if is_ordered(items, compare) {
			return items
		}
		length = items.len()
		var $from = items
		var $to = items
		var $width = 1
		while $width < length {
			merged = merge_runs($from, $to, $width, compare)
			$to = $from
			$from = merged
			$width = $width * 2
		}
		$from
	}
}

is_ordered : List(a), (a, a -> [Before, Same, After]) -> Bool
is_ordered = |items, compare| {
	var $index = 1
	while $index < items.len() {
		if compare(list_at(items, $index - 1), list_at(items, $index)) == After {
			return False
		}
		$index = $index + 1
	}
	True
}

## Merge each pair of sorted runs of `width` items from `from` into `to`.
merge_runs : List(a), List(a), U64, (a, a -> [Before, Same, After]) -> List(a)
merge_runs = |from, to, width, compare| {
	length = from.len()
	var $to = to
	var $at = 0
	var $left = 0
	var $middle = U64.min(width, length)
	var $right = $middle
	while $at < length {
		end = U64.min($middle + width, length)
		take_left = $left < $middle and ($right >= end or compare(list_at(from, $left), list_at(from, $right)) != After)
		if take_left {
			$to = list_set($to, $at, list_at(from, $left))
			$left = $left + 1
		} else {
			$to = list_set($to, $at, list_at(from, $right))
			$right = $right + 1
		}
		$at = $at + 1
		if $at == end {
			$left = end
			$middle = U64.min(end + width, length)
			$right = $middle
		}
	}
	$to
}

list_at : List(a), U64 -> a
list_at = |items, index| items.get(index) ?? crash "sort index escaped its list"

list_set : List(a), U64, a -> List(a)
list_set = |items, index, value| items.set(index, value) ?? crash "sort index escaped its list"

TestItem : { key : U64, position : U64 }

by_key : TestItem, TestItem -> [Before, Same, After]
by_key = |left, right| if (left.key < right.key) Before else if (left.key > right.key) After else Same

## `modulus` controls how many items have the same key.
test_items : U64, U64 -> List(TestItem)
test_items = |count, modulus| {
	var $state = 7
	var $items = []
	while $items.len() < count {
		$state = ($state * 48271) % 2147483647
		$items = $items.append({ key: $state % modulus, position: $items.len() })
	}
	$items
}

## Each length from 0 to 70 gives the order of the builtin sort when the
## position decides between equal keys. Thus the order is correct and stable.
expect {
	exact = |left, right| if (left.key == right.key) left.position.order_relative_to(right.position) else left.key.order_relative_to(right.key)
	var $count = 0
	var $differences = 0
	while $count <= 70 {
		for modulus in [1, 3, 1000000] {
			items = test_items($count, modulus)
			if KernelSort.sort_with(items, by_key) != items.sort_with(exact) {
				$differences = $differences + 1
			}
		}
		$count = $count + 1
	}
	$differences == 0
}

## Descending input and input with one item out of place are also sorted.
expect {
	descending = [5, 4, 3, 2, 1].map(|key| { key, position: 0 })
	displaced = [1, 2, 3, 5, 4].map(|key| { key, position: 0 })
	ascending = [1, 2, 3, 4, 5].map(|key| { key, position: 0 })
	KernelSort.sort_with(descending, by_key) == ascending and KernelSort.sort_with(displaced, by_key) == ascending
}
