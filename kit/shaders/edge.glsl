vec2 unfold(vec2 place, vec2 extent, float side) {
    if (side < 0.5)
        return place.yx;
    if (side < 1.5)
        return vec2(place.y, extent.x - place.x);
    if (side < 2.5)
        return place;
    return vec2(place.x, extent.y - place.y);
}

float breadth(vec2 extent, float side) {
    return side < 1.5 ? extent.x : extent.y;
}
