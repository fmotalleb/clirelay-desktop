import 'dart:convert';

// The gateway exposes model IDs, not Codex capability metadata. Use conservative
// defaults instead of enabling reasoning controls or model-specific features.
String modelCatalog(List<String> models) =>
    const JsonEncoder.withIndent('  ').convert({
      'models': [
        for (final (index, id) in models.indexed)
          {
            'slug': id,
            'display_name': id,
            'visibility': 'list',
            'supported_in_api': true,
            'priority': index,
            'supported_reasoning_levels': [],
            'shell_type': 'shell_command',
            'base_instructions': 'You are a coding assistant.',
            'supports_reasoning_summaries': false,
            'support_verbosity': false,
            'truncation_policy': {'mode': 'tokens', 'limit': 10000},
            'supports_parallel_tool_calls': false,
            'experimental_supported_tools': [],
          },
      ],
    });
