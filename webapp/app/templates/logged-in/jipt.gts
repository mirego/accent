import RouteTemplate from 'ember-route-template';
import type {RouteTemplateSignature} from 'accent-webapp/utils/route-template-signature';
import JiptHeader from 'accent-webapp/components/jipt-header/index';
import RevisionSelector from 'accent-webapp/components/revision-selector/index';
import {fn} from '@ember/helper';
import {htmlSafe} from '@ember/template';
import {pageTitle} from 'ember-page-title';
import t from 'ember-intl/helpers/t';
export default RouteTemplate<RouteTemplateSignature>(
  <template>
    {{pageTitle @controller.model.project.name}}
    {{pageTitle (t 'general.page_titles.jipt')}}

    {{! prettier-ignore }}
    <style>
      body {
        --body-background: #fff;
        {{htmlSafe @controller.colors}}
      }
    </style>

    <div data-project-font-family={{@controller.model.project.fontFamily}}>
      <JiptHeader @project={{@controller.model.project}} />

      <RevisionSelector
        @jipt={{true}}
        @revisions={{@controller.revisions}}
        @revision={{@controller.revision.id}}
        @withRevisionsCount={{false}}
        @onSelect={{fn @controller.selectRevision}}
      />

      {{outlet}}
    </div>
  </template>
);
