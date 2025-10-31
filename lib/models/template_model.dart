class TemplateModel {
  final String id;
  final String name;
  final String description;
  final String content;
  final String category;
  final List<String> tags;

  const TemplateModel({
    required this.id,
    required this.name,
    required this.description,
    required this.content,
    this.category = 'General',
    this.tags = const [],
  });

  static List<TemplateModel> getDefaultTemplates() {
    return [
      TemplateModel(
        id: 'meeting',
        name: 'Meeting Notes',
        description: 'Template for taking meeting notes',
        content: '''# Meeting Notes

**Date:** ${DateTime.now().toString().split(' ')[0]}
**Attendees:** 
- 

**Agenda:**
1. 
2. 
3. 

**Discussion Points:**
- 

**Action Items:**
- [ ] 
- [ ] 

**Next Steps:**
- 

**Summary:**
''',
        category: 'Work',
        tags: ['meeting', 'work'],
      ),
      TemplateModel(
        id: 'todo',
        name: 'Todo List',
        description: 'Simple todo list template',
        content: '''# Todo List

**Priority Tasks:**
- [ ] 
- [ ] 
- [ ] 

**Medium Priority:**
- [ ] 
- [ ] 

**Low Priority:**
- [ ] 
- [ ] 

**Completed:**
- [ ] 
''',
        category: 'Todo',
        tags: ['todo', 'tasks'],
      ),
      TemplateModel(
        id: 'journal',
        name: 'Journal Entry',
        description: 'Daily journal entry template',
        content: '''# Journal Entry

**Date:** ${DateTime.now().toString().split(' ')[0]}

**Today's Highlights:**
- 

**What I Learned:**
- 

**Gratitude:**
- 

**Goals for Tomorrow:**
- 

**Reflection:**
''',
        category: 'Personal',
        tags: ['journal', 'personal'],
      ),
      TemplateModel(
        id: 'idea',
        name: 'Idea Note',
        description: 'Template for capturing ideas',
        content: '''# Idea: [Your Idea Title]

**Description:**
[Describe your idea here]

**Why it matters:**
- 

**Potential Benefits:**
- 

**Challenges:**
- 

**Next Steps:**
- [ ] 
- [ ] 

**Resources Needed:**
- 

**Notes:**
''',
        category: 'Ideas',
        tags: ['idea', 'brainstorm'],
      ),
      TemplateModel(
        id: 'project',
        name: 'Project Plan',
        description: 'Template for project planning',
        content: '''# Project: [Project Name]

**Objective:**
[Project objective]

**Timeline:**
- Start Date: 
- End Date: 
- Milestones:
  1. 
  2. 
  3. 

**Team Members:**
- 

**Resources:**
- 

**Tasks:**
- [ ] 
- [ ] 
- [ ] 

**Risks & Mitigation:**
- Risk: 
  - Mitigation: 

**Success Criteria:**
- 

**Notes:**
''',
        category: 'Work',
        tags: ['project', 'planning'],
      ),
    ];
  }

  static TemplateModel? getTemplateById(String id) {
    try {
      return getDefaultTemplates().firstWhere((template) => template.id == id);
    } catch (e) {
      return null;
    }
  }
}
