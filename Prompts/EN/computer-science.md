# Computer Science

Collection of awesome prompts for computer science academic work.

## Research Areas
- Artificial Intelligence
- Machine Learning
- Data Science
- Software Engineering
- Computer Vision
- Natural Language Processing
- Cybersecurity
- Human-Computer Interaction
- Algorithms and Data Structures
- Distributed Systems

## Prompt Categories
- Literature Review
- Research Proposals
- Technical Writing
- Code Documentation
- Experiment Design
- Data Analysis
- Paper Reviews
- Reproducibility

### Check how a paper and its code compute F1

**Tags:** `Machine Learning` | `Reproducibility`

**Description:** Compare the reported F1 with the evaluation code before you rerun a classifier.

**Prompt:**
```
Paper excerpt and result table: [paste here]
Evaluation code and configuration: [paste here]

Compare the data split, class labels, decision threshold and F1 averaging method (micro, macro or weighted).
Make a table with one row per item. Cite the passage and the code line. Mark each item as a match, a mismatch or unknown.
For the first mismatch, give a minimal test that would reveal it. If evidence is missing, ask for it. Do not invent a score or claim to have run the code.
```
