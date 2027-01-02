# Awesome Prompts for Academic Work

[![CI](https://github.com/BevalZ/Awesome-prompt-in-CLI/actions/workflows/quality.yml/badge.svg)](https://github.com/BevalZ/Awesome-prompt-in-CLI/actions)

Search academic prompts in your terminal, preview the full text, and copy a prompt into your research workflow. You can also [browse the collection on GitHub](Prompts).

[Search](#2-search-existing-prompts) · [Categories](#-categories-overview) · [Languages](#-comprehensive-multilingual-support) · [Add a prompt](#-contributing) · [Tools](#-tools-reference) · [Help](#-support)

## Quick start

Use Git and Bash 4 or later. On Windows, run these commands in Git Bash or WSL.

```bash
git clone https://github.com/BevalZ/Awesome-prompt-in-CLI.git
cd Awesome-prompt-in-CLI
bash scripts/search_prompts.sh -c computer-science F1
```

Select `1` to read [Check how a paper and its code compute F1](Prompts/EN/computer-science.md#check-how-a-paper-and-its-code-compute-f1). Copy the text and replace the two bracketed fields with your paper excerpt and evaluation code. For example, if the paper reports macro F1 and the code uses a weighted average, the comparison should flag that difference.

Run `bash main.sh` to open the menu. Choose `2` to search or `7` to change your settings. See [common tasks](#common-tasks) for direct commands.

## Overview

The [English index](Prompts/prompt_index.json) includes general academic work, mathematics and statistics, medical sciences, and computer science. The other category files list research areas and tags for future contributions. [Translation coverage](#-comprehensive-multilingual-support) varies by category.

## 🌐 Cross-Platform Support

The Windows launchers use an installed Bash environment.

### ✅ Supported Platforms

| Platform | Environment | Launch Command |
|----------|-------------|----------------|
| **Windows** | CMD | `main.bat` |
| **Windows** | PowerShell | `.\main.ps1` |
| **Windows** | Git Bash | `bash main.sh` |
| **Windows** | WSL (Ubuntu/Debian) | `bash main.sh` |
| **Windows** | Cygwin | `bash main.sh` |
| **Linux** | bash/zsh/sh | `bash main.sh` |
| **macOS** | bash/zsh | `bash main.sh` |

Use `SHOW_COLORS=false bash main.sh` for plain output. Install jq to build or check the prompt index.

### 🚀 Quick Start by Platform

<details>
<summary><strong>Windows Users (Click to expand)</strong></summary>

#### Option 1: CMD (Recommended for Windows)
```cmd
cd path\to\Awesome-prompt-in-CLI
main.bat
```

#### Option 2: PowerShell
```powershell
cd path\to\Awesome-prompt-in-CLI
.\main.ps1
```

#### Option 3: Git Bash
```bash
cd /d/path/to/Awesome-prompt-in-CLI
bash main.sh
```

#### Option 4: WSL (Windows Subsystem for Linux)
```bash
cd /mnt/d/path/to/Awesome-prompt-in-CLI
bash main.sh
```

</details>

<details>
<summary><strong>Linux Users (Click to expand)</strong></summary>

```bash
cd ~/path/to/Awesome-prompt-in-CLI
bash main.sh
# Or make it executable and run directly:
chmod +x main.sh
./main.sh
```

</details>

<details>
<summary><strong>macOS Users (Click to expand)</strong></summary>

```bash
cd ~/path/to/Awesome-prompt-in-CLI
bash main.sh
# Or make it executable and run directly:
chmod +x main.sh
./main.sh
```

**Note**: macOS Catalina+ uses Zsh by default, but Bash is still available.

</details>

### 🧪 Testing

A comprehensive test suite is included to verify cross-platform compatibility:

```bash
bash test/cross_platform_test.sh
```

This runs 10 automated tests covering:
- OS detection
- Path conversion
- Environment detection
- Function exports
- Integration testing

### 🔍 Quality Checks

[Quality Checks](https://github.com/BevalZ/Awesome-prompt-in-CLI/actions) runs ShellCheck, Bats, prompt validation, and a version check. To run the local checks, install jq and ShellCheck, then fetch the Bats submodule.

```bash
git submodule update --init --recursive
bash scripts/lint.sh
bash scripts/test.sh
bash scripts/check_index_fresh.sh
bash scripts/utils/validate_prompts_sync.sh
```

See the [testing guide](docs/TESTING.md) for setup and troubleshooting.

## Common tasks

<details>
<summary>Search, add, and browse prompts</summary>

### 🔍 Find a Prompt
```bash
./scripts/search_prompts.sh machine learning
./scripts/search_prompts.sh -i  # interactive mode
```

### ➕ Add a New Prompt
```bash
./scripts/add_prompt.sh
# Follow the interactive prompts
```

### 📂 Browse Categories
```bash
./scripts/search_prompts.sh -l  # list all categories
./scripts/manage_categories.sh -l  # list areas/categories
```

### 🌍 Use Different Languages
Navigate to: `Prompts/[LANGUAGE]/` (e.g., `Prompts/ZH/`, `Prompts/JP/`)

</details>

### Using the CLI Tools

Run these commands in the repository root.

#### 1. Add New Prompts
```bash
./scripts/add_prompt.sh
```
Interactive tool for adding new academic prompts with proper formatting and validation.

#### 2. Search Existing Prompts
```bash
./scripts/search_prompts.sh machine learning
./scripts/search_prompts.sh -c computer-science F1
./scripts/search_prompts.sh "Data Analysis"
```
Search matches literal text and ignores case. Quote a phrase to search for it as a unit. Separate arguments match any of the terms.

In a terminal, press `n` or `p` and Enter to change pages. Enter a result number to read the full prompt. Choose `3` to return to the same page. Redirected output includes all results.

#### 3. Manage Categories
```bash
./scripts/manage_categories.sh
./scripts/manage_categories.sh -c computer-science
```
Tool for managing Research Areas and Prompt Categories in existing files.

#### 4. Translation Tools
```bash
./scripts/translate_prompts.sh -s
./scripts/translate_prompts.sh -v
./scripts/translate_prompts.sh -c
```
`-s` counts files by language. Use `-v` to find missing category files. A row showing `12/12` means all 12 languages have that file, even if some copies are empty. Use `-c` to compare prompt counts by language.

## 📚 Documentation

See the [documentation index](docs/README.md) for contributor and developer guides.

<details>
<summary><strong>📖 Detailed Documentation Sections</strong></summary>

- [Detailed Tool Documentation](#-detailed-tool-documentation)
- [Prompt Formatting Guidelines](#-prompt-formatting-guidelines)  
- [Comprehensive Multilingual Support](#-comprehensive-multilingual-support)

</details>

## 🛠️ Features

### Add Prompt Tool (`add_prompt.sh`)
- **🎯 Interactive Interface**: Step-by-step guidance through prompt creation
- **🌍 Cross-Platform**: Works on Linux, macOS, and Windows (Git Bash/WSL)
- **🔍 English Detection**: Warns if content doesn't appear to be in English
- **Index**: Rebuilds the English index after you save a prompt
- **📋 Category Selection**: Choose from available research areas and prompt categories
- **👀 Preview**: Review your prompt before adding it to the file
- **✅ Validation**: Ensures required fields meet minimum length requirements

### Search Tool (`search_prompts.sh`)
- **🔍 Keyword Search**: Search across all prompts by keywords
- **📂 Category Filtering**: Search within specific academic categories
- **Tags**: Search for a tag as a quoted phrase
- **💬 Interactive Mode**: User-friendly search interface
- **Preview**: Select a result number to read the prompt
- **⚡ Fast Performance**: Optimized search algorithms

### Category Management (`manage_categories.sh`)
- **📋 View Current Items**: See all existing Research Areas and Prompt Categories
- **➕ Add New Items**: Easily add new areas or categories
- **🔄 Batch Operations**: Add multiple items in one session
- **✅ Duplicate Prevention**: Prevents adding items that already exist
- **🎯 Interactive Interface**: User-friendly management interface

## 📁 Repository Structure

```
Awesome-prompt-in-CLI/
├── Prompts/
│   ├── EN/                          # English prompts
│   ├── JP/                          # Japanese prompts (日本語)
│   ├── ZH/                          # Chinese prompts (中文)
│   ├── DE/                          # German prompts (Deutsch)
│   ├── FR/                          # French prompts (Français)
│   ├── ES/                          # Spanish prompts (Español)
│   ├── IT/                          # Italian prompts (Italiano)
│   ├── PT/                          # Portuguese prompts (Português)
│   ├── RU/                          # Russian prompts (Русский)
│   ├── AR/                          # Arabic prompts (العربية)
│   ├── KO/                          # Korean prompts (한국어)
│   └── HI/                          # Hindi prompts (हिन्दी)
│       └── Each folder contains:
│           ├── business-management.md
│           ├── computer-science.md
│           ├── engineering.md
│           ├── general.md
│           ├── humanities.md
│           ├── mathematics-statistics.md
│           ├── medical-sciences.md
│           ├── natural-sciences.md
│           └── social-sciences.md
├── scripts/                         # CLI tools
│   ├── add_prompt.sh               # Tool for adding prompts
│   ├── search_prompts.sh           # Tool for searching prompts
│   └── manage_categories.sh        # Tool for managing categories
├── main.sh                         # Main menu entry point
├── docs/development/AI-Rules.md    # AI assistant guidelines
└── README.md                       # This file
```

## 🎨 Prompt Format

All prompts follow a standardized format for consistency:

````markdown
### [Descriptive title]

**Tags:** `Research Area` | `Prompt Category`

**Description:** Brief explanation of what this prompt helps with and when to use it.

**Prompt:**
```
[The actual prompt text goes here]
```
````

## Getting started

Follow the [quick start](#quick-start) to clone the repository. You need write access to your local copy to add prompts.

### Usage examples

#### Adding a New Prompt
```bash
./scripts/add_prompt.sh
# Follow the interactive prompts to add your academic prompt
```

#### Searching for Prompts
```bash
# Search for either word
./scripts/search_prompts.sh machine learning

# Search in computer science category
./scripts/search_prompts.sh -c computer-science F1

# Interactive search mode
./scripts/search_prompts.sh -i

# Search for a phrase in the title, tags, description, or body
./scripts/search_prompts.sh "Literature Review"
```

#### Managing Categories
```bash
# Interactive category management
./scripts/manage_categories.sh

# Manage specific category
./scripts/manage_categories.sh -c computer-science

# List all categories and their items
./scripts/manage_categories.sh -l
```

## 🤝 Contributing

We welcome contributions! Here's how to contribute:

1. **Fork the repository**
2. **Add your prompts** using the CLI tool: `./scripts/add_prompt.sh`
3. **Follow the format** specified in [prompt formatting guidelines](#-prompt-formatting-guidelines)
4. **Test your prompts** to ensure they work effectively
5. **Submit a pull request** with a clear description

### Contribution Guidelines
- Use the provided CLI tools for consistency
- Follow the standardized prompt format
- Ensure prompts are academic-focused and high-quality
- Test prompts before submitting
- Provide clear, descriptive titles and descriptions

## 📊 Categories Overview

| Category | Research Areas | Prompt Categories |
|----------|----------------|-------------------|
| **Computer Science** | AI, ML, Data Science, Software Engineering | Literature Review, Technical Writing, Code Documentation |
| **Natural Sciences** | Physics, Chemistry, Biology, Environmental Science | Experimental Design, Data Analysis, Research Methodology |
| **Engineering** | Mechanical, Electrical, Civil, Biomedical | Design Process, Technical Documentation, Problem Solving |
| **Medical Sciences** | Clinical Medicine, Public Health, Biomedical Research | Case Studies, Clinical Trials, Evidence-Based Medicine |
| **Social Sciences** | Psychology, Sociology, Political Science | Qualitative Research, Survey Design, Theory Development |
| **Humanities** | Literature, Philosophy, History, Art History | Critical Analysis, Textual Interpretation, Historical Research |
| **Mathematics & Statistics** | Pure Math, Applied Math, Statistics | Proof Writing, Statistical Analysis, Mathematical Modeling |
| **Business & Management** | Strategy, Marketing, Finance, Operations | Case Study Analysis, Strategic Planning, Market Research |
| **General Academic** | Interdisciplinary Studies, Academic Writing, Research Methodology | General Research, Academic Writing, Study Strategies |

## 🔧 Tools Reference

### Quick Commands
```bash
# Add a new prompt
./scripts/add_prompt.sh

# Search for prompts
./scripts/search_prompts.sh [keywords]
./scripts/search_prompts.sh -c [category] [keywords]
./scripts/search_prompts.sh "Machine Learning"
./scripts/search_prompts.sh -i  # interactive mode

# Manage categories
./scripts/manage_categories.sh
./scripts/manage_categories.sh -c [category]
./scripts/manage_categories.sh -l  # list all

# Translation tools
./scripts/translate_prompts.sh -s  # status
./scripts/translate_prompts.sh -v  # find missing category files
./scripts/translate_prompts.sh -c  # count prompts

# Get help
./scripts/search_prompts.sh --help
./scripts/manage_categories.sh --help
./scripts/translate_prompts.sh --help
```

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- Contributors who have added high-quality academic prompts
- The academic community for inspiration and feedback
- Open source tools and libraries that make this project possible

## 📞 Support

- **Issues**: Report bugs or request features via GitHub Issues
- See the [contributor guide](docs/CONTRIBUTING.md) for the review process.

---

## 📖 Detailed Tool Documentation

<details>
<summary><strong>🔧 Add Prompt CLI Tool (add_prompt.sh)</strong></summary>

### Add Prompt CLI Tool (`add_prompt.sh`)

Interactive command-line tool for adding academic prompts following standardized formatting guidelines.

#### Add a prompt
```bash
./scripts/add_prompt.sh
```

#### Input checks and preview
- **🎯 Interactive Interface**: Step-by-step guidance through prompt creation
- **🌍 Cross-Platform**: Works on Linux, macOS, and Windows (Git Bash/WSL)
- **🔍 English Detection**: Warns if content doesn't appear to be in English
- **Index**: Rebuilds the English index after you save a prompt
- **📋 Category Selection**: Choose from available research areas and prompt categories
- **👀 Preview**: Review your prompt before adding it to the file
- **✅ Validation**: Ensures required fields meet minimum length requirements

#### Workflow
1. Select academic category (computer-science, natural-sciences, etc.)
2. Enter descriptive prompt title
3. Choose research area from the category's list
4. Choose prompt category from the category's list  
5. Provide 1-2 sentence description
6. Enter the actual prompt text (multi-line supported)
7. Preview the formatted prompt
8. Confirm to add to the markdown file

#### Requirements
- Bash 4.0+ (built-in on most systems)
- Write access to the Prompts/EN/ directory
- English content (warnings shown for non-English text)

#### Example Session
```
🚀 Academic Prompt Addition Tool

📂 Select Category:
1. business-management
2. computer-science
3. engineering
...
Select (1-9): 2

📝 Enter prompt title: Research Paper Structure Generator
🔬 Select Research Area: Machine Learning
📋 Select Prompt Category: Technical Writing
📖 Enter description: Generates structured outlines for ML research papers
✍️  Enter the prompt text: (multi-line input)
📋 Preview: (shows formatted prompt)
💾 Add this prompt? (Y/n): y
✅ Prompt successfully added!
```

</details>

<details>
<summary><strong>📂 Category Management Tool (manage_categories.sh)</strong></summary>

### Category Management Tool (`manage_categories.sh`)

Tool for managing Research Areas and Prompt Categories in existing prompt markdown files.

#### Category actions
- **View existing items**: See all current Research Areas and Prompt Categories
- **Add new items**: Easily add new Research Areas or Prompt Categories
- **Interactive mode**: User-friendly interface for managing categories
- **Batch listing**: View all categories and their items at once
- **Validation**: Prevents duplicate entries

#### Manage a category

**Interactive Mode (Default)**
```bash
./scripts/manage_categories.sh
```
This launches an interactive menu where you can:
1. Select a category file to manage
2. View existing Research Areas and Prompt Categories
3. Add new items to either section

**Manage Specific Category**
```bash
./scripts/manage_categories.sh -c computer-science
```
Directly manage a specific category file (e.g., `computer-science.md`)

**List All Categories and Items**
```bash
./scripts/manage_categories.sh -l
```
Display all categories with their current Research Areas and Prompt Categories

**Help**
```bash
./scripts/manage_categories.sh --help
```
Show usage information and examples

#### How It Works
1. **Shows Current State**: Before adding anything, the tool displays existing Research Areas and Prompt Categories
2. **Prevents Duplicates**: Checks if an item already exists before adding
3. **Safe Editing**: Uses sed to safely insert new items in the correct sections
4. **Maintains Format**: Preserves the markdown structure and formatting

#### Example Workflow
1. Run `./scripts/manage_categories.sh`
2. Select a category (e.g., "computer-science")
3. View existing Research Areas and Prompt Categories
4. Choose to add a new Research Area or Prompt Category
5. Enter the new item name
6. The tool adds it to the file and confirms success

#### File Structure
The tool works with markdown files in the `Prompts/EN/` directory that have this structure:

```markdown
# Category Title

## Research Areas
- Area 1
- Area 2
- ...

## Prompt Categories
- Category 1
- Category 2
- ...
```

#### Benefits
- **Consistency**: Ensures all category files maintain the same structure
- **Efficiency**: Quick way to add new areas/categories without manual editing
- **Safety**: Prevents accidental duplication or formatting issues
- **Visibility**: Shows what already exists before adding new items

</details>

<details>
<summary><strong>🔍 Search Tool (search_prompts.sh)</strong></summary>

### Search options

Search the files for your current interface language.

#### Search commands
```bash
# Basic search
./scripts/search_prompts.sh machine learning

# Search with options
./scripts/search_prompts.sh -c computer-science F1
./scripts/search_prompts.sh "Data Analysis"
./scripts/search_prompts.sh -i  # interactive mode

# List categories
./scripts/search_prompts.sh -l
```

#### Search results
- **🔍 Keyword Search**: Search across all prompts by keywords
- **📂 Category Filtering**: Search within specific academic categories
- **Tags**: Search for a tag as a quoted phrase
- **💬 Interactive Mode**: User-friendly search interface
- **Preview**: Select a result number to read the prompt
- **⚡ Fast Performance**: Optimized search algorithms

#### Options
- `-c, --category CATEGORY`: Search in specific category file
- `-i, --interactive` starts a search session.
- `-l, --list-categories` lists category names.
- `-b, --browse-categories` opens the category browser.
- `-h, --help` prints usage and examples.

</details>

## 📋 Prompt Formatting Guidelines

<details>
<summary><strong>📝 Complete Formatting Guide (Click to expand)</strong></summary>

This section outlines the standard format for adding prompts to the academic prompt collection.

### How to Add Prompts

When contributing a new prompt to any category markdown file, follow this standardized format:

#### Format Structure

````markdown
### [Descriptive title]

**Tags:** `Research Area` | `Prompt Category`

**Description:** Brief explanation of what this prompt helps with and when to use it.

**Prompt:**
```
[The actual prompt text goes here]
```
````

### Rules

1. Append the new entry at the end of the file. Its position determines its index ID.
2. **Title**: Clear, descriptive title that summarizes the prompt's purpose
3. **Tags**: 
   - First tag: One of the Research Areas from the category's markdown file
   - Second tag: One of the Prompt Categories from the category's markdown file
4. **Description**: 1-2 sentences explaining the prompt's use case and benefits
5. **Prompt**: The actual prompt text, enclosed in code blocks for readability

### Examples

#### Computer Science Example

````markdown
### Machine Learning Literature Review Assistant

**Tags:** `Machine Learning` | `Literature Review`

**Description:** Helps structure and organize literature reviews for ML research papers by identifying key themes and research gaps.

**Prompt:**
```
You are an expert machine learning researcher conducting a literature review. Please help me analyze the following papers on [TOPIC] and:

1. Identify the main research themes and approaches
2. Summarize key findings and methodologies 
3. Highlight research gaps and future directions
4. Organize findings into a coherent narrative structure

Papers: [LIST_OF_PAPERS]
```
````

#### Natural Sciences Example

````markdown
### Experimental Design Optimizer

**Tags:** `Biology` | `Experimental Design`

**Description:** Assists in designing robust biological experiments by considering variables, controls, and statistical power.

**Prompt:**
```
As an experienced research biologist, help me design an experiment to investigate [RESEARCH_QUESTION]. Please:

1. Identify key variables (independent, dependent, controlled)
2. Suggest appropriate sample sizes and statistical tests
3. Recommend controls and replication strategies
4. Address potential confounding factors
5. Outline data collection protocols

Research context: [CONTEXT]
Available resources: [RESOURCES]
```
````

### Best Practices

- **Specificity**: Make prompts specific to academic contexts
- **Flexibility**: Use placeholders like [TOPIC], [RESEARCH_QUESTION] for customization
- **Structure**: Include numbered steps or clear instructions
- **Context**: Provide role-based context ("As an expert researcher...")
- **Completeness**: Ensure prompts guide users through complete workflows

### File Organization

- Each category has its own markdown file in `/Prompts/EN/`
- Keep translations in the same order as the English prompts
- Use the Research Areas and Prompt Categories defined in each file for consistent tagging

</details>

## 🌍 Comprehensive Multilingual Support

Each language has a directory with nine category files. Some files contain only a list of topics and tags. The F1 example is available in every directory.

| Language | Directory | Language | Directory |
| --- | --- | --- | --- |
| English | [EN](Prompts/EN) | Japanese | [JP](Prompts/JP) |
| Chinese | [ZH](Prompts/ZH) | German | [DE](Prompts/DE) |
| French | [FR](Prompts/FR) | Spanish | [ES](Prompts/ES) |
| Italian | [IT](Prompts/IT) | Portuguese | [PT](Prompts/PT) |
| Russian | [RU](Prompts/RU) | Arabic | [AR](Prompts/AR) |
| Korean | [KO](Prompts/KO) | Hindi | [HI](Prompts/HI) |

Run `bash scripts/utils/validate_prompts_sync.sh` to compare entry counts against English. Check the order manually before you copy a translation by position.
