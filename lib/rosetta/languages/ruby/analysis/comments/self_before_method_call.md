Inside a class, you can call its other methods without `self.`: `prep(layers)` works the same as `self.prep(layers)`. Ruby only needs `self.` when you call a setter, such as `self.name = value`.
