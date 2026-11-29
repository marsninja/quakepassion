impl Flood.flood with Area entry {
    self.visited += 1;
    nbrs = [here -->];
    for i in range(len(nbrs)) {
        visit [nbrs[i]];
    }
}
