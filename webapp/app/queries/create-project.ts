import {gql} from '@apollo/client/core';
import type {ProjectFontFamily} from 'accent-webapp/queries/project';

export interface CreateProjectVariables {
  name: string;
  mainColor: string;
  logo: string;
  fontFamily: ProjectFontFamily;
  languageId: string;
}

export interface CreateProjectResponse {
  createProject: {
    project: {
      id: string;
    };

    errors: any;
  };
}

export default gql`
  mutation ProjectCreate(
    $name: String!
    $mainColor: String!
    $logo: String
    $fontFamily: ProjectFontFamily!
    $languageId: ID!
  ) {
    createProject(
      name: $name
      mainColor: $mainColor
      logo: $logo
      fontFamily: $fontFamily
      languageId: $languageId
    ) {
      project {
        id
      }

      errors
    }
  }
`;
