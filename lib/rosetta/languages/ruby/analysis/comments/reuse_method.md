Your `%{method}` method does the same thing as the `%{helper}` method already does. Rather than duplicating code, you could call `%{helper}` from `%{method}` to keep the logic in one place.
