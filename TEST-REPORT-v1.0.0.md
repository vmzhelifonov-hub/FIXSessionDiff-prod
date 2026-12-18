# Test report вЂ” FIXSessionDiff v1.0.0

This file is a verbatim record of the quality-gate commands run against the exact source tree that produced the [v1.0.0 release](https://github.com/vmzhelifonov-hub/FIXSessionDiff-prod/releases/tag/v1.0.0) binaries.

## Environment

| | |
|---|---|
| Date | 2026-12-18 |
| Source commit | `929e944bb21e07e5912a02f2701a949a0faa2b31` (tag `v1.0.0`) |
| Working tree | clean (`git status --porcelain` empty) |
| OS | Windows 11 Pro for Workshops, x64 |
| Rust | `rustc 1.91.1 (ed61e7d7e 2025-11-07)`, `cargo 1.91.1 (ea2d97820 2025-10-10)` |

## Commands

```
cargo test --workspace
cargo clippy --workspace --all-targets -- -D warnings
cargo fmt --all --check
```

## Result: 167 passed, 0 failed

| Suite | Tests | Result |
|---|---:|---|
| `src/main.rs` unittests (admin binary) | 0 | ok |
| `src/main.rs` unittests | 1 | ok |
| `tests/cli_tests.rs` | 26 | ok |
| `src/lib.rs` unittests (core) | 86 | ok |
| `tests/behavioral_q_tests.rs` | 6 | ok |
| `tests/comparison_d_tests.rs` | 7 | ok |
| `tests/events_lane_tests.rs` | 4 | ok |
| `tests/fixtures_oracle.rs` | 1 | ok |
| `tests/golden_reports.rs` | 2 | ok |
| `tests/input_p_tests.rs` | 11 | ok |
| `tests/order_o_tests.rs` | 10 | ok |
| `tests/schemas.rs` | 4 | ok |
| `tests/session_s_tests.rs` | 9 | ok |
| Doc-tests (`fixsession_core`) | 0 | ok |
| **Total** | **167** | **0 failed** |

`cargo clippy --workspace --all-targets -- -D warnings`: **clean** (exit 0).
`cargo fmt --all --check`: **clean** (exit 0).

Continuous fuzzing of the framer and the session model (cargo-fuzz, committed corpus plus a budgeted search per run) executes in CI.

## Verbatim `cargo test --workspace` output

<details>
<summary>Full output (252 lines)</summary>

```
    Finished `test` profile [unoptimized + debuginfo] target(s) in 1.03s
     Running unittests src\main.rs (target\debug\deps\fixsession_admin-5568da65fff14b62.exe)

running 0 tests

test result: ok. 0 passed; 0 failed; 0 ignored; 0 measured; 0 filtered out; finished in 0.00s

     Running unittests src\main.rs (target\debug\deps\fixsession-943c8061eb7ff6e7.exe)

running 1 test
test tests::summary_line_shape ... ok

test result: ok. 1 passed; 0 failed; 0 ignored; 0 measured; 0 filtered out; finished in 0.00s

     Running tests\cli_tests.rs (target\debug\deps\cli_tests-b4d7e697bb9341cd.exe)

running 26 tests
test t_expired_license_is_78 ... ok
test t_diff_inconclusive_handshake_only ... ok
test t_diff_fail_on_price_diff ... ok
test t_diff_pass_identical ... ok
test t_bad_config_is_config_usage ... ok
test t_json_file_written_on_success ... ok
test t_html_report_written ... ok
test t_json_stdout_moves_summary_to_stderr ... ok
test t_explicit_pairs_swap_buckets ... ok
test t_json_file_published_no_clobber ... ok
test t_corrupted_license_signature_is_78 ... ok
test t_explicit_selector_not_observed_is_finding ... ok
test t_license_gate_precedes_input_reading ... ok
test t_missing_config_is_input_open ... ok
test t_missing_license_is_78 ... ok
test t_missing_input_is_input_open ... ok
test t_order_pair_without_session_pair_is_map_unresolved ... ok
test t_profile_file_conflicts_with_profile ... ok
test t_profile_file_bad_digest_is_usage ... ok
test t_profile_file_missing_dir_is_usage ... ok
test t_quiet_prints_nothing ... ok
test t_report_dash_is_usage ... ok
test t_same_inputs_auto_fails_without_pairs ... ok
test t_unknown_profile_is_usage ... ok
test t_profile_file_replaces_embedded ... ok
test t_wrong_product_and_scope_are_78 ... ok

test result: ok. 26 passed; 0 failed; 0 ignored; 0 measured; 0 filtered out; finished in 0.48s

     Running unittests src\lib.rs (target\debug\deps\fixsession_core-1553e839f3d828d1.exe)

running 86 tests
test config::tests::floats_forbidden ... ok
test config::tests::coalesce_in_strict_rejected ... ok
test config::tests::duplicate_pair_sides_rejected ... ok
test config::tests::full_document_parses ... ok
test config::tests::schema_version_required ... ok
test config::tests::participant_rules ... ok
test config::tests::unknown_keys_and_bad_values_rejected ... ok
test config::tests::minimal_document_uses_defaults ... ok
test config::tests::depth_cap ... ok
test config::tests::trading_day_rules ... ok
test config::tests::yaml_document_parses ... ok
test config::tests::yaml_restrictions ... ok
test config::tests::oversized_config_rejected ... ok
test evidence::tests::finding_codes_match_schema_taxonomy ... ok
test fields::tests::bad_qty_grammar_is_f_field ... ok
test fields::tests::group_382_1_375_valid ... ok
test fields::tests::empty_tag_and_bad_tag_are_syntax ... ok
test fields::tests::group_count_2_is_f_group ... ok
test fields::tests::data_without_length_is_flagged ... ok
test fields::tests::duplicate_scalar_is_f_group ... ok
test fields::tests::bad_enum_value_is_f_unsupported ... ok
test fields::tests::group_member_without_count_is_f_group ... ok
test fields::tests::ignored_explicit_values_pass ... ok
test fields::tests::length_data_pair_recognized_and_unsupported ... ok
test fields::tests::parses_simple_order_body ... ok
test fields::tests::unknown_tag_9999_is_f_unsupported ... ok
test fields::tests::wrong_direction_flagged_for_labeled_line ... ok
test framing::tests::checksum_math ... ok
test fields::tests::wrong_msg_type_flagged ... ok
test framing::tests::detection_bom_and_leading_space_are_trim_faults ... ok
test framing::tests::line_pipe_checksum_computed_over_restored_soh ... ok
test framing::tests::line_pipe_crlf_labels_and_offsets ... ok
test framing::tests::line_soh_after_blank_lines_detected ... ok
test framing::tests::raw_body_length_off_by_one_fails_and_resyncs ... ok
test fields::tests::tag_count_over_256_is_limit ... ok
test framing::tests::raw_garbage_tail_reports_boundary ... ok
test framing::tests::raw_resync_recovers_next_frame_after_checksum_fault ... ok
test framing::tests::raw_single_frame_offsets_and_body ... ok
test framing::tests::raw_truncated_last_frame_reports_truncation ... ok
test framing::tests::whole_file_hash_covers_every_byte_in_line_mode ... ok
test input::tests::checksum_fault_is_f_frame_with_offset ... ok
test input::tests::explicit_format_skips_detection ... ok
test input::tests::clean_raw_capture_hashes_and_frames ... ok
test input::tests::line_pipe_labels_flow_through ... ok
test input::tests::unknown_tag_issue_has_field_range ... ok
test lexical_tests::date_calendar_validation ... ok
test lexical_tests::code_is_single_visible_char ... ok
test input::tests::wrong_begin_string_is_f_scope ... ok
test lexical_tests::interner_is_deduplicating ... ok
test lexical_tests::price_mul_qty_checked ... ok
test lexical_tests::price_parses_and_normalizes ... ok
test lexical_tests::price_rejects_bad_grammar ... ok
test lexical_tests::qty_accepts_twelve_digits_and_leading_zeros ... ok
test lexical_tests::qty_checked_math_bounded ... ok
test lexical_tests::tag_rejects_leading_zero_and_zero ... ok
test lexical_tests::text_rejects_control_and_bidi ... ok
test lexical_tests::timestamp_shapes ... ok
test lexical_tests::token_charset_and_length ... ok
test license::tests::civil_from_days_round_trip ... ok
test license::tests::embedded_test_key_is_well_formed ... ok
test framing::tests::raw_frame_starting_at_chunk_edge_is_not_dropped ... ok
test framing::tests::raw_frame_size_cap_65536_exact_ok_over_limit ... ok
test framing::tests::line_frame_cap_boundary ... ok
test license::tests::schema_and_shape_refuse ... ok
test license::tests::tampered_payload_refuses ... ok
test license::tests::signature_swapped_between_licenses_refuses ... ok
test profile::tests::canonical_json_is_sorted_and_compact ... ok
test profile::tests::manifest_identity_is_frozen ... ok
test profile::tests::message_types_sorted_and_closed ... ok
test profile::tests::source_checksums_present ... ok
test license::tests::valid_license_verifies ... ok
test profile::tests::profile_digest_matches_index ... ok
test profile::tests::revision_constraints_require_new_id_for_semantic_change ... ok
test license::tests::wrong_key_refuses ... ok
test profile::tests::sources_registry_order ... ok
test profile::tests::valid_from_is_smp_launch_date ... ok
test wire::tests::recognizes_and_direction_helpers ... ok
test wire::tests::embedded_table_is_consistent ... ok
test profile::tests::wire_and_rules_digests_match_canonical_recompute ... ok
test license::tests::expiry_date_is_inclusive ... ok
test license::tests::wrong_product_and_scope_refuse ... ok
test evidence::tests::unknown_finding_code_rejected ... ok
test evidence::tests::pass_requires_complete ... ok
test evidence::tests::pass_report_validates ... ok
test evidence::tests::fail_report_requires_breaking ... ok
test evidence::tests::inconclusive_report_rules ... ok

test result: ok. 86 passed; 0 failed; 0 ignored; 0 measured; 0 filtered out; finished in 1.18s

     Running tests\behavioral_q_tests.rs (target\debug\deps\behavioral_q_tests-0297e95888027ba1.exe)

running 6 tests
test t_eq02_answered_test_request_is_noise ... ok
test t_eq02_unanswered_test_request_still_reported ... ok
test t_eq04_price_mix_still_fails ... ok
test t_q02_determinism_byte_identical ... ok
test t_eq04_coalesce_granularity_passes ... ok
test t_q06_capacity_smoke ... ok

test result: ok. 6 passed; 0 failed; 0 ignored; 0 measured; 0 filtered out; finished in 1.48s

     Running tests\comparison_d_tests.rs (target\debug\deps\comparison_d_tests-cf5e74d8b93ecf6a.exe)

running 7 tests
test t_s10_empty_runs_inconclusive ... ok
test t_d_unmatched_order_breaks ... ok
test t_d_identical_self_run_passes ... ok
test t_d_representation_does_not_matter ... ok
test t_s01_heartbeat_negotiation_differs_fails ... ok
test t_d_extra_fill_fails ... ok
test t_g_json_report_is_deterministic ... ok

test result: ok. 7 passed; 0 failed; 0 ignored; 0 measured; 0 filtered out; finished in 0.98s

     Running tests\events_lane_tests.rs (target\debug\deps\events_lane_tests-734a43aa7ef887e9.exe)

running 4 tests
test t_sequence_lane_suppressed_when_other_lane_reported ... ok
test t_identical_runs_have_empty_sequence_difference ... ok
test t_extra_pending_cancel_is_a_sequence_difference ... ok
test t_status_snapshot_noise_in_behavioral_mode ... ok

test result: ok. 4 passed; 0 failed; 0 ignored; 0 measured; 0 filtered out; finished in 0.01s

     Running tests\fixtures_oracle.rs (target\debug\deps\fixtures_oracle-e38613545653f96f.exe)

running 1 test
test demo_fixtures_match_frozen_a3_values ... ok

test result: ok. 1 passed; 0 failed; 0 ignored; 0 measured; 0 filtered out; finished in 0.00s

     Running tests\golden_reports.rs (target\debug\deps\golden_reports-9d850de30cefd592.exe)

running 2 tests
test golden_scenarios_cover_the_verdicts ... ok
test golden_reports_are_byte_stable ... ok

test result: ok. 2 passed; 0 failed; 0 ignored; 0 measured; 0 filtered out; finished in 0.02s

     Running tests\input_p_tests.rs (target\debug\deps\input_p_tests-e81f1339192bd3e5.exe)

running 11 tests
test fault_kinds_are_distinguishable ... ok
test t_p05_truncation_and_garbage_tail ... ok
test t_p03_checksum_variants ... ok
test t_p08_duplicate_scalar_is_f_group ... ok
test t_p04_wrong_begin_string_is_f_scope ... ok
test t_p09_ignored_unknown_and_data_pair ... ok
test t_p07_group_shapes ... ok
test t_p02_body_length_off_by_one_recovers_logout ... ok
test t_p01_raw_and_line_pipe_seven_frames ... ok
test t_p06_limits_and_exact_boundary ... ok
test malformed_random_bytes_do_not_panic ... ok

test result: ok. 11 passed; 0 failed; 0 ignored; 0 measured; 0 filtered out; finished in 0.05s

     Running tests\order_o_tests.rs (target\debug\deps\order_o_tests-b32fdef55ed9a1de.exe)

running 10 tests
test t_o02_invalid_new_order_rejected ... ok
test t_o10_duplicate_new_request ... ok
test t_o01_pending_new_then_live ... ok
test t_o12_identity_collisions ... ok
test t_n02_break_unknown_reference ... ok
test t_o03_ledger_progression ... ok
test t_n01_break_applied_once ... ok
test t_o13_open_request_at_window_end ... ok
test t_o04_cancel_solicited_and_unsolicited ... ok
test t_o07_replace_accept_and_reject ... ok

test result: ok. 10 passed; 0 failed; 0 ignored; 0 measured; 0 filtered out; finished in 0.01s

     Running tests\schemas.rs (target\debug\deps\schemas-d99e486e8c8687a7.exe)

running 4 tests
test config_schema_rejects_unknown_keys_and_bad_types ... ok
test config_schema_accepts_minimal_defaults ... ok
test config_schema_accepts_full_document ... ok
test report_schema_compiles ... ok

test result: ok. 4 passed; 0 failed; 0 ignored; 0 measured; 0 filtered out; finished in 0.78s

     Running tests\session_s_tests.rs (target\debug\deps\session_s_tests-535e0f7a7432cac8.exe)

running 9 tests
test t_s10_empty_run_no_coverage ... ok
test t_s02_v_gap_from_omitted_heartbeat ... ok
test t_s01_shifted_initial_sequences_are_technical ... ok
test t_s12_session_reject_and_unknown_direction ... ok
test t_s11_test_request_answer ... ok
test t_s06_forward_and_noop_reset ... ok
test t_s07_episodes_and_early_business ... ok
test t_s05_gapfill_coverage ... ok
test t_s03_replay_echo_variants ... ok

test result: ok. 9 passed; 0 failed; 0 ignored; 0 measured; 0 filtered out; finished in 0.01s

   Doc-tests fixsession_core

running 0 tests

test result: ok. 0 passed; 0 failed; 0 ignored; 0 measured; 0 filtered out; finished in 0.00s
```

</details>
