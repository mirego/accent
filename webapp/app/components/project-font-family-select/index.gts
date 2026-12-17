import Component from '@glimmer/component';
import {action} from '@ember/object';
import {on} from '@ember/modifier';
import type {ProjectFontFamily} from 'accent-webapp/queries/project';
import eq from 'ember-truth-helpers/helpers/eq';
import t from 'ember-intl/helpers/t';

interface Args {
  value: ProjectFontFamily;
  onChange: (value: ProjectFontFamily) => void;
}

export default class ProjectFontFamilySelect extends Component<Args> {
  <template>
    <label class='field'>
      <span>{{t 'general.project_font_family.label'}}</span>
      <select {{on 'change' this.change}}>
        <option value='ACCENT' selected={{eq @value 'ACCENT'}}>
          {{t 'general.project_font_family.accent'}}
        </option>
        <option value='SYSTEM' selected={{eq @value 'SYSTEM'}}>
          {{t 'general.project_font_family.system'}}
        </option>
      </select>
    </label>

    <style scoped>
      .field {
        display: flex;
        flex-direction: column;
        align-items: flex-start;
        gap: 4px;
        font-size: 11px;
        font-weight: bold;
      }

      select {
        height: 40px;
        padding: 0 8px;
        border: 2px solid var(--input-border-color);
        border-radius: var(--border-radius);
        background: var(--input-background);
        color: var(--input-color);
      }
    </style>
  </template>

  @action
  change(event: Event) {
    const target = event.target as HTMLSelectElement;

    this.args.onChange(target.value as ProjectFontFamily);
  }
}
