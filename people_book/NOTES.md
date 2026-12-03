
# Lab 12 – Notes

## Part 1 – Setup and API

### 1. Why does seed matter?

When we use the same seed, the API returns the same people.
Without a seed, each request generates a different random set.
A seed makes pagination predictable and helps us write repeatable tests.

### 2. JSON structure

- Nested object: `location.coordinates.latitude`
- Value sent as a string: `location.coordinates.latitude`
- Unique identifier: `login.uuid`

### 3. Postcode runtime types

Postcodes can have different runtime types depending on nationality.
Some are integers and others are strings. We should use
`.toString()` to handle both safely.

### 4. Gender filter with seed

The gender parameter filters the returned users.
The seeded request should still return users matching the
requested gender. This should be verified by inspecting the response.

### 5. Why is there no total?

The API does not provide a total number of available people.
Therefore, we cannot calculate the exact number of remaining pages
or know the final page in advance.
