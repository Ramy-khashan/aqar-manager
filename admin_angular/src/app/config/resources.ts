import { ResourceDef } from '../core/models';

/** Every resource shown in the dashboard. Generated from the API spec; edit freely. */
export const RESOURCES: ResourceDef[] = [
  {
    key: 'properties',
    label: 'Properties',
    singular: 'Property',
    icon: 'apartment',
    route: 'properties',
    fields: [
      {
        name: 'name',
        label: 'Name',
        type: 'string',
        required: true,
        list: true
      },
      {
        name: 'type',
        label: 'Type',
        type: 'enum',
        list: true,
        options: [
          'apartment',
          'villa',
          'building',
          'shop',
          'other'
        ]
      },
      {
        name: 'address',
        label: 'Address',
        type: 'string',
        list: true
      },
      {
        name: 'cover_image_url',
        label: 'Cover image URL',
        type: 'string'
      },
      {
        name: 'started_at',
        label: 'Started at',
        type: 'date',
        list: true
      },
      {
        name: 'closed_at',
        label: 'Closed at',
        type: 'date'
      }
    ]
  },
  {
    key: 'stages',
    label: 'Stages',
    singular: 'Stage',
    icon: 'stairs',
    route: 'stages',
    fields: [
      {
        name: 'property',
        label: 'Property',
        type: 'relation',
        required: true,
        list: true,
        relationRoute: 'properties',
        display: 'name',
        column: 'property_id'
      },
      {
        name: 'name',
        label: 'Name',
        type: 'string',
        required: true,
        list: true
      },
      {
        name: 'deadline',
        label: 'Deadline',
        type: 'date',
        list: true
      },
      {
        name: 'budget_min',
        label: 'Budget min',
        type: 'decimal',
        list: true
      },
      {
        name: 'budget_max',
        label: 'Budget max',
        type: 'decimal',
        list: true
      },
      {
        name: 'started_at',
        label: 'Started at',
        type: 'date'
      },
      {
        name: 'closed_at',
        label: 'Closed at',
        type: 'date'
      }
    ]
  },
  {
    key: 'tasks',
    label: 'Tasks',
    singular: 'Task',
    icon: 'task_alt',
    route: 'tasks',
    fields: [
      {
        name: 'stage',
        label: 'Stage',
        type: 'relation',
        required: true,
        list: true,
        relationRoute: 'stages',
        display: 'name',
        column: 'stage_id'
      },
      {
        name: 'title',
        label: 'Title',
        type: 'string',
        required: true,
        list: true
      },
      {
        name: 'description',
        label: 'Description',
        type: 'text'
      },
      {
        name: 'deadline',
        label: 'Deadline',
        type: 'date',
        list: true
      },
      {
        name: 'started_at',
        label: 'Started at',
        type: 'date',
        list: true
      },
      {
        name: 'closed_at',
        label: 'Closed at',
        type: 'date',
        list: true
      }
    ]
  },
  {
    key: 'expenses',
    label: 'Expenses',
    singular: 'Expense',
    icon: 'payments',
    route: 'expenses',
    fields: [
      {
        name: 'property',
        label: 'Property',
        type: 'relation',
        required: true,
        list: true,
        relationRoute: 'properties',
        display: 'name',
        column: 'property_id'
      },
      {
        name: 'stage',
        label: 'Stage',
        type: 'relation',
        list: true,
        relationRoute: 'stages',
        display: 'name',
        column: 'stage_id'
      },
      {
        name: 'title',
        label: 'Title',
        type: 'string',
        required: true,
        list: true
      },
      {
        name: 'amount',
        label: 'Amount',
        type: 'decimal',
        required: true,
        list: true
      },
      {
        name: 'currency',
        label: 'Currency',
        type: 'string',
        list: true
      },
      {
        name: 'date',
        label: 'Date',
        type: 'date',
        list: true
      },
      {
        name: 'receipt_image_url',
        label: 'Receipt image URL',
        type: 'string'
      },
      {
        name: 'notes',
        label: 'Notes',
        type: 'text'
      }
    ]
  },
  {
    key: 'notes',
    label: 'Follow-up notes',
    singular: 'Note',
    icon: 'sticky_note_2',
    route: 'follow_up_notes',
    fields: [
      {
        name: 'property',
        label: 'Property',
        type: 'relation',
        required: true,
        list: true,
        relationRoute: 'properties',
        display: 'name',
        column: 'property_id'
      },
      {
        name: 'body',
        label: 'Body',
        type: 'text',
        required: true,
        list: true
      }
    ]
  }
];
