fn main() {
    tonic_prost_build::configure()
        .compile_protos(&["../Proto/appattest.proto"], &["../Proto"])
        .unwrap();
}
