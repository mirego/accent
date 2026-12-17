import {gql} from '@apollo/client/core';

export type ProjectFontFamily = 'ACCENT' | 'SYSTEM';

export interface ProjectQueryVariables {
  projectId: string;
}

export interface ProjectQueryResponseProject {
  id: string;
  name: string;
  mainColor: string;
  logo: string;
  fontFamily: ProjectFontFamily;

  viewerPermissions: string[];

  documents: {
    entries: Array<{
      id: string;
      path: string;
      format: string;
    }>;
  };

  revisions: Array<{
    id: string;
    name: string;
    isMaster: boolean;

    language: {
      id: string;
      slug: string;
      name: string;
    };
  }>;
}

export interface ProjectQueryResponseDocumentFormat {
  slug: string;
  name: string;
  extension: string;
}

export interface ProjectQueryResponseRole {
  slug: string;
}

export interface ProjectQueryResponse {
  roles: ProjectQueryResponseRole[];
  documentFormats: ProjectQueryResponseDocumentFormat[];
  viewer: {
    project: ProjectQueryResponseProject;
  };
}

export default gql`
  query Project($projectId: ID!) {
    roles {
      slug
    }

    documentFormats {
      slug
      name
      extension
    }

    viewer {
      project(id: $projectId) {
        id
        name
        mainColor
        logo
        fontFamily

        viewerPermissions

        documents {
          entries {
            id
            path
            format
          }
        }

        versions {
          entries {
            id
            tag
          }
        }

        revisions {
          id
          name
          slug
          isMaster

          language {
            id
            slug
            name
          }
        }
      }
    }
  }
`;
