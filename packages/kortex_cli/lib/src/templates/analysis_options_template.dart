import 'pubspec_template.dart';

String analysisOptionsTemplate() =>
    '''
include: package:flutter_lints/flutter.yaml

plugins:
  kortex_lint: $kortexLintVersionConstraint

formatter:
  trailing_commas: preserve

analyzer:
  errors:
    deprecated_member_use: ignore
  exclude:
    - build/**
    - android/**
    - ios/**
    - web/**
    - windows/**
    - macos/**
    - linux/**

linter:
  rules:
    - prefer_const_constructors
    - prefer_const_literals_to_create_immutables
    - require_trailing_commas
    - always_declare_return_types
    - avoid_dynamic_calls
    - avoid_annotating_with_dynamic
    - prefer_final_locals
    - avoid_positional_boolean_parameters
    - avoid_void_async
    - no_self_assignments
''';
