use gr_ir::{EdgeDir, EdgeSpec, EdgeStyle, GraphSpec, MagneticLaplacian, NodeSpec};
use petgraph::graph::UnGraph;
use serde::Deserialize;
use std::collections::{HashMap, HashSet};

#[derive(Deserialize)]
pub struct Record {
    pub key: String,
    pub name: String,
    pub status: String,
    pub detail: String,
    pub source: String,
    #[serde(default)]
    pub strategies: Vec<String>,
    pub tags: Vec<String>,
    topics: Vec<String>,
    pub files: Vec<String>,
}

#[derive(Clone, Copy, PartialEq, Debug)]
pub enum Layer {
    Plan,
    Topic,
    Evidence,
    Strategy,
}

pub struct Node {
    pub data: Record,
    pub home: usize,
    pub cut: bool,
    pub seed: f32,
    pub lift: f32,
}

pub struct Atlas {
    pub nodes: Vec<Node>,
    pub hubs: usize,
    pub links: Vec<(usize, usize, Layer)>,
    pub gains: [f32; 4],
    pub lap: MagneticLaplacian,
    pub signal: Vec<f32>,
}

impl Atlas {
    pub fn load() -> std::io::Result<Self> {
        let path = std::env::current_exe()?.with_file_name("atlas.json");
        let path = if path.is_file() {
            path
        } else {
            std::path::Path::new(env!("CARGO_MANIFEST_DIR")).join("atlas.json")
        };
        let rows: Vec<Record> = serde_json::from_slice(&std::fs::read(&path).map_err(|e| {
            std::io::Error::new(e.kind(), format!("{e}: run python view-primes/index.py first"))
        })?)?;
        if rows.is_empty() {
            return Err(std::io::Error::other("No records in the index"));
        }
        Ok(Self::new(rows))
    }

    fn new(rows: Vec<Record>) -> Self {
        let mut nodes = vec![];
        let mut hubs = HashMap::new();
        let mut links = vec![];
        let mut pending = vec![];
        let mut owners = HashMap::<String, Vec<usize>>::new();
        let mut titles = HashMap::new();
        for r in &rows {
            if let Some(id) = r.key.strip_prefix("Plan ") {
                titles.insert(id.to_owned(), r.name.clone());
            }
        }
        for row in rows {
            let mut connections = vec![];
            for (layer, names) in [
                (Layer::Strategy, &row.strategies),
                (Layer::Plan, &row.tags),
                (Layer::Topic, &row.topics),
            ] {
                for name in names {
                    let id = *hubs.entry((layer as usize, name.clone())).or_insert_with(|| {
                        let i = nodes.len();
                        let status = match layer {
                            Layer::Plan=>"BOARD",
                            Layer::Strategy=>"STRATEGY",
                            Layer::Topic=>"TOPIC",
                            Layer::Evidence=>unreachable!("Source edges connect records")
                        };
                        let title = if layer == Layer::Plan {
                            titles.get(name).cloned().unwrap_or_else(||name.clone())
                        } else {name.clone()};
                        let data = Record {
                            key: name.clone(), name: title, status: status.into(),
                            detail: match layer {
                                Layer::Plan=>"Recorded TODO membership.",
                                Layer::Strategy=>"Working approach from strategies.tsv. Membership is an editorial choice.",
                                _=>"Suggested from text. Check the record before adopting a strategy.",
                            }.into(),
                            source: String::new(), strategies:vec![], tags: vec![], topics: vec![], files: vec![]
                        };
                        nodes.push(Node{data,home:i,cut:false,seed:0.,lift:0.});
                        i
                    });
                    connections.push((id, layer));
                }
            }
            pending.push((row, connections));
        }
        let count = nodes.len();
        for (row, connections) in pending {
            let i = nodes.len();
            let home = connections.first().map_or(usize::MAX, |c| c.0);
            for (id, kind) in connections {
                links.push((id, i, kind));
            }
            for f in &row.files {
                owners.entry(f.clone()).or_default().push(i);
            }
            nodes.push(Node { data: row, home, cut: false, seed: 0., lift: 0. });
        }
        // One edge per pair even when two notes cite the same files.
        let mut seen = HashSet::new();
        for group in owners.values() {
            for (k, &a) in group.iter().enumerate() {
                for &b in &group[..k] {
                    if seen.insert((a, b)) {
                        links.push((a, b, Layer::Evidence));
                    }
                }
            }
        }
        links.sort_by_key(|&(a, b, _)| (a, b));
        let mut atlas = Self {
            nodes,
            hubs: count,
            links,
            gains: [1., 0.36, 0.8, 1.25],
            lap: MagneticLaplacian::from_spec(&GraphSpec::default(), 0.),
            signal: vec![],
        };
        atlas.rebuild();
        atlas
    }

    pub fn rebuild(&mut self) {
        let mut spec = GraphSpec::default();
        let mut simple = UnGraph::<(), ()>::new_undirected();
        for _ in &self.nodes {
            spec.graph.add_node(NodeSpec::default());
            simple.add_node(());
        }
        for &(a, b, kind) in &self.links {
            let weight = self.gains[kind as usize];
            if weight <= 0. {
                continue;
            }
            simple.update_edge(
                petgraph::graph::NodeIndex::new(a),
                petgraph::graph::NodeIndex::new(b),
                (),
            );
            spec.graph.add_edge(
                petgraph::graph::NodeIndex::new(a),
                petgraph::graph::NodeIndex::new(b),
                EdgeSpec {
                    label: None,
                    dir: EdgeDir::None,
                    style: EdgeStyle::Solid,
                    constraint: true,
                    minlen: 1,
                    weight,
                },
            );
        }
        for n in &mut self.nodes {
            n.cut = false;
        }
        for idx in graphalgs::connect::articulation_points(&simple) {
            self.nodes[idx.index()].cut = true;
        }
        self.lap = MagneticLaplacian::from_spec(&spec, 0.);
    }

    pub fn diffuse(&mut self, selected: usize, steps: usize, mix: f32) {
        let n = self.nodes.len();
        let mut x: Vec<_> = self.nodes.iter().map(|node| node.seed).collect();
        x[selected] = 1.;
        let mut lx = vec![0.; n];
        let zeros = vec![0.; n];
        let mut imag = zeros.clone();
        // With charge zero and undirected edges there is no imaginary flow.
        // The source is a pulse. A zero-degree row keeps its initial value.
        for _ in 0..steps {
            self.lap.apply_normalized(&x, &zeros, &mut lx, &mut imag);
            for (a, d) in x.iter_mut().zip(&lx) {
                *a -= mix * d;
            }
        }
        self.signal = x;
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn channels_are_independent() {
        let rows = serde_json::from_str(r#"[
        {"key":"a","name":"A","status":"OPEN","detail":"","source":"","tags":["S"],"topics":["T"],"strategies":["Goal"],"files":["x"]},
        {"key":"b","name":"B","status":"CLOSED","detail":"","source":"","tags":[],"topics":[],"files":["x"]}
        ]"#).unwrap();
        let mut g = Atlas::new(rows);
        assert!(g.nodes[3].cut);
        for layer in 0..4 {
            g.gains = [0.; 4];
            g.gains[layer] = 1.;
            g.rebuild();
            g.diffuse(3, 1, 0.5);
            for (i, peer) in [1, 2, 4, 0].into_iter().enumerate() {
                assert_eq!(g.signal[peer] > 0., layer == i);
            }
        }
    }
}
